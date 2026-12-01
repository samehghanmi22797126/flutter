#!/usr/bin/env bash
# Deploys the notification backend (backend/, a Cloudflare Worker) with the
# Firebase service account key it needs to send push notifications.
#
#   tools/deploy_backend.sh path/to/service-account.json
#
# The key comes from the Firebase console: Project settings > Service accounts >
# Generate new private key. It is uploaded as a Worker secret and never stored
# in the repository.
set -euo pipefail

key=${1:?usage: tools/deploy_backend.sh path/to/service-account.json}
[ -f "$key" ] || { echo "No such file: $key" >&2; exit 1; }
cd "$(dirname "$0")/../backend"

secrets=$(mktemp)
trap 'rm -f "$secrets"' EXIT
python3 - "$key" "$secrets" <<'EOF'
import json, sys
key = json.load(open(sys.argv[1]))
assert key.get("type") == "service_account", "not a service account key"
assert key.get("project_id") == "prochain-train-tn", f"key is for {key.get('project_id')}"
json.dump({"FIREBASE_SERVICE_ACCOUNT": json.dumps(key)}, open(sys.argv[2], "w"))
EOF

npm install --no-audit --no-fund
npx cf deploy --secrets-file "$secrets" --message "Prochain Train notification backend"
echo
echo "Deployed. Build the app with the Worker's URL, e.g.:"
echo "  flutter build apk --dart-define=NOTIFY_URL=https://prochain-train-notify.<your-subdomain>.workers.dev"
