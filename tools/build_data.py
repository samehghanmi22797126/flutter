#!/usr/bin/env python3
"""Builds the app's data from data/network.json and data/station_names_ar.csv.

Writes:
  data/seed.json           what tools/seed_firestore.py uploads to Firestore:
                           the timetable's version, the lines, the stations
                           and every train.
  assets/data/timetable.json
                           the same, bundled in the app: what it shows before
                           it has reached Firestore once, and offline.
  assets/data/tracks.json  the track between consecutive stops, for the map.

Run it after changing anything in data/:  python3 tools/build_data.py
"""

import csv
import hashlib
import json
import math
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"

# Stations of two lines closer than this are the same place to a traveller.
SAME_PLACE_M = 150.0

LINES = {
    # id: (Arabic name, colour)
    "erriadh": ("تونس – الرياض", "#0277BD"),
    "bougatfa": ("الخط E · تونس – بوقطفة", "#8E24AA"),
    "gobaa": ("الخط D · تونس – القباعة المدينة", "#EF6C00"),
    "sahel": ("مترو الساحل · سوسة – المهدية", "#2E7D32"),
}


def metres(a, b):
    la1, la2 = math.radians(a[0]), math.radians(b[0])
    h = (
        math.sin((la2 - la1) / 2) ** 2
        + math.cos(la1) * math.cos(la2) * math.sin(math.radians(b[1] - a[1]) / 2) ** 2
    )
    return 2 * 6371000 * math.asin(math.sqrt(h))


def slug(name):
    plain = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", plain.lower()).strip("-")


def main():
    network = json.loads((DATA / "network.json").read_text())
    with (DATA / "station_names_ar.csv").open() as f:
        arabic = {row["station"]: row["name_ar"] for row in csv.DictReader(f)}

    lines, trains, places, tracks = [], [], [], {}
    for line in network["lines"]:
        name_ar, colour = LINES[line["id"]]
        geo = line["geo"]["stations"]
        lines.append(
            {
                "id": line["id"],
                "name": line["name"],
                "nameAr": name_ar,
                "region": line["region"],
                "color": colour,
                "stations": line["stations"],
                "directions": [d["stations"] for d in line["directions"]],
            }
        )
        for index, direction in enumerate(line["directions"]):
            for train in direction["trains"]:
                trains.append(
                    {
                        "id": f'{line["id"]}-{index}-{train["n"]}',
                        "line": line["id"],
                        "direction": index,
                        "number": train["n"],
                        "days": train["days"],
                        "times": train["times"],
                    }
                )
        tracks[line["id"]] = {
            key: [[round(p[0], 5), round(p[1], 5)] for p in points]
            for key, points in line["geo"]["paths"].items()
        }
        for station in line["stations"]:
            point = geo[station][:2]
            place = next(
                (p for p in places if metres(point, (p["lat"], p["lon"])) < SAME_PLACE_M),
                None,
            )
            if place is None:
                place = {
                    "id": slug(station),
                    "name": station,
                    "nameAr": arabic.get(station, station),
                    "lat": point[0],
                    "lon": point[1],
                    "region": line["region"],
                    "estimated": bool(geo[station][2]),
                    "lines": [],
                }
                places.append(place)
            stop = {"line": line["id"], "station": station}
            if stop not in place["lines"]:
                place["lines"].append(stop)

    body = {
        "validFrom": network["valid_from"],
        "validTo": network["valid_to"],
        "lines": lines,
        "stations": places,
        "trains": trains,
    }
    version = hashlib.sha256(json.dumps(body, sort_keys=True).encode()).hexdigest()[:12]
    seed = {"version": version, **body}
    (DATA / "seed.json").write_text(json.dumps(seed, ensure_ascii=False, indent=1) + "\n")
    (ROOT / "assets" / "data").mkdir(parents=True, exist_ok=True)
    (ROOT / "assets" / "data" / "timetable.json").write_text(
        json.dumps(seed, ensure_ascii=False, separators=(",", ":"))
    )
    out = ROOT / "assets" / "data" / "tracks.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(tracks, separators=(",", ":")))
    print(
        f"version {version}: {len(lines)} lines, {len(places)} stations, "
        f"{len(trains)} trains; tracks {out.stat().st_size // 1024} KB"
    )


if __name__ == "__main__":
    main()
