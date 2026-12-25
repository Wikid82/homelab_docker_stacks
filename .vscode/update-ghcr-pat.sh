#!/usr/bin/env bash
#
# Update the ghcr.io Personal Access Token stored in ~/.docker/config.json.
# Prompts for the token with hidden input so it never lands in shell history
# or on the command line. Run every ~90 days when the GitHub PAT expires.
#
# Needs a fine-grained token with "read:packages" (or a classic token with the
# read:packages scope). Generate one at: https://github.com/settings/tokens
#
set -euo pipefail

DEFAULT_USER="Wikid82"
CONFIG="${HOME}/.docker/config.json"

read -rp "GitHub username [${DEFAULT_USER}]: " GH_USER
GH_USER="${GH_USER:-$DEFAULT_USER}"

read -rsp "New GitHub PAT (input hidden): " PAT
echo
if [[ -z "${PAT}" ]]; then
  echo "No token entered — aborting, nothing changed." >&2
  exit 1
fi

GH_USER="${GH_USER}" PAT="${PAT}" CONFIG="${CONFIG}" python3 - <<'PY'
import base64, json, os

cfg = os.environ["CONFIG"]
user = os.environ["GH_USER"]
pat = os.environ["PAT"]

try:
    with open(cfg) as fh:
        data = json.load(fh)
except FileNotFoundError:
    data = {}

data.setdefault("auths", {})["ghcr.io"] = {
    "auth": base64.b64encode(f"{user}:{pat}".encode()).decode()
}

os.makedirs(os.path.dirname(cfg), exist_ok=True)
with open(cfg, "w") as fh:
    json.dump(data, fh, indent=2)

print(f"Updated ghcr.io auth for '{user}' in {cfg}")
PY

unset PAT

echo "Verifying with a pull of a public ghcr.io image..."
if docker pull ghcr.io/meeb/tubesync:latest >/dev/null 2>&1; then
  echo "✅ ghcr.io authentication works."
else
  echo "⚠️  Pull still failed. Double-check the username and that the token has read:packages." >&2
  exit 1
fi
