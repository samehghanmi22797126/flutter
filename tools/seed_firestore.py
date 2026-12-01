#!/usr/bin/env python3
"""Uploads data/seed.json (built by tools/build_data.py) to Firestore.

It signs in as the timetable editor, the one Firebase account that
firestore.rules lets write the timetable, and goes through the normal client
API with its ID token, so the security rules apply. No admin credentials.

The editor's email and password are read from ~/.config/prochain-train/editor.json
(or $PROCHAIN_EDITOR_FILE): {"email": "...", "password": "..."}.
`--create-editor` creates that account and file, and prints its UID to put in
firestore.rules.

Usage:
  python3 tools/seed_firestore.py --create-editor   # once
  python3 tools/seed_firestore.py                    # after each build_data.py
  python3 tools/seed_firestore.py --emulator         # the local Firestore emulator
"""

import argparse
import json
import os
import secrets
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GOOGLE_SERVICES = ROOT / "android" / "app" / "google-services.json"
EDITOR_FILE = Path(
    os.environ.get(
        "PROCHAIN_EDITOR_FILE",
        Path.home() / ".config" / "prochain-train" / "editor.json",
    )
)
EDITOR_EMAIL = "timetable-editor@example.com"
BATCH = 400


def project():
    config = json.loads(GOOGLE_SERVICES.read_text())
    return config["project_info"]["project_id"], config["client"][0]["api_key"][0]["current_key"]


def call(url, body=None, token=None, method=None):
    data = None if body is None else json.dumps(body).encode()
    request = urllib.request.Request(url, data=data, method=method or ("POST" if data else "GET"))
    request.add_header("Content-Type", "application/json")
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            text = response.read()
            return json.loads(text) if text else {}
    except urllib.error.HTTPError as error:
        sys.exit(f"{error.code} from {url.split('?')[0]}: {error.read().decode()[:500]}")


def value(v):
    """A Python value as a Firestore REST value."""
    if v is None:
        return {"nullValue": None}
    if isinstance(v, bool):
        return {"booleanValue": v}
    if isinstance(v, int):
        return {"integerValue": str(v)}
    if isinstance(v, float):
        return {"doubleValue": v}
    if isinstance(v, str):
        return {"stringValue": v}
    if isinstance(v, list):
        return {"arrayValue": {"values": [value(x) for x in v]}}
    if isinstance(v, dict):
        return {"mapValue": {"fields": {k: value(x) for k, x in v.items()}}}
    raise TypeError(type(v))


def create_editor(api_key):
    if EDITOR_FILE.exists():
        sys.exit(f"{EDITOR_FILE} already exists")
    password = secrets.token_urlsafe(24)
    result = call(
        f"https://identitytoolkit.googleapis.com/v1/accounts:signUp?key={api_key}",
        {"email": EDITOR_EMAIL, "password": password, "returnSecureToken": True},
    )
    EDITOR_FILE.parent.mkdir(parents=True, exist_ok=True)
    EDITOR_FILE.touch(mode=0o600)
    EDITOR_FILE.write_text(json.dumps({"email": EDITOR_EMAIL, "password": password}))
    print(f"Created the timetable editor. UID: {result['localId']}")
    print(f"Credentials saved to {EDITOR_FILE}. Put the UID in firestore.rules.")


def sign_in(api_key):
    editor = json.loads(EDITOR_FILE.read_text())
    result = call(
        f"https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key={api_key}",
        {**editor, "returnSecureToken": True},
    )
    return result["idToken"]


def existing_ids(base, token, collection):
    ids, page = set(), None
    while True:
        url = f"{base}/{collection}?pageSize=300&mask.fieldPaths=__name__"
        if page:
            url += f"&pageToken={page}"
        result = call(url, token=token)
        ids.update(d["name"].rsplit("/", 1)[1] for d in result.get("documents", []))
        page = result.get("nextPageToken")
        if not page:
            return ids


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--create-editor", action="store_true")
    parser.add_argument(
        "--emulator",
        nargs="?",
        const="localhost:8080",
        help="upload to the Firestore emulator (default localhost:8080) instead",
    )
    args = parser.parse_args()
    project_id, api_key = project()
    if args.create_editor:
        create_editor(api_key)
        return

    seed = json.loads((ROOT / "data" / "seed.json").read_text())
    root = f"projects/{project_id}/databases/(default)/documents"
    if args.emulator:
        # The emulator lets "owner" bypass the rules.
        token = "owner"
        base = f"http://{args.emulator}/v1/{root}"
    else:
        token = sign_in(api_key)
        base = f"https://firestore.googleapis.com/v1/{root}"

    writes = []
    for collection in ("lines", "stations", "trains"):
        wanted = {doc["id"]: doc for doc in seed[collection]}
        for doc_id, doc in wanted.items():
            fields = {k: v for k, v in doc.items() if k != "id"}
            # Nested lists aren't allowed in Firestore: a line's directions
            # become a list of maps.
            if collection == "lines":
                fields["directions"] = [{"stations": d} for d in fields["directions"]]
            writes.append(
                {"update": {"name": f"{root}/{collection}/{doc_id}", "fields": value(fields)["mapValue"]["fields"]}}
            )
        for stale in existing_ids(base, token, collection) - wanted.keys():
            writes.append({"delete": f"{root}/{collection}/{stale}"})
    # Written last, so the app never sees a new version before its data.
    meta = {"version": seed["version"], "validFrom": seed["validFrom"], "validTo": seed["validTo"]}
    writes.append({"update": {"name": f"{root}/meta/timetable", "fields": value(meta)["mapValue"]["fields"]}})

    for start in range(0, len(writes), BATCH):
        call(f"{base}:commit", {"writes": writes[start : start + BATCH]}, token=token)
    print(f"Uploaded timetable {seed['version']}: {len(writes)} writes")


if __name__ == "__main__":
    main()
