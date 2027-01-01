#!/bin/bash
set -euo pipefail

REPO_API="https://api.github.com/repos/concordservices/unixdev/contents/scripts"
INSTALL_DIR="/usr/local/bin"

if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "[INFO] Docker not found. Installing docker.io silently..."
    $SUDO apt-get update -qq
    DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq docker.io
fi

for tool in curl python3; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "[INFO] Installing $tool..."
        $SUDO apt-get update -qq
        DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y -qq "$tool"
    fi
done

# Ensure INSTALL_DIR is on PATH
case ":$PATH:" in
    *":$INSTALL_DIR:"*) ;;
    *)
        echo "[WARNING] $INSTALL_DIR is not in PATH. Add: export PATH=\"$INSTALL_DIR:\$PATH\""
        ;;
esac

TMP_DIR=$(mktemp -d /tmp/unixdev-install.XXXXXX)
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fsSL -H "Accept: application/vnd.github+json" "$REPO_API" -o "$TMP_DIR/entries.json"

python3 - "$TMP_DIR/entries.json" "$TMP_DIR/downloads.tsv" <<'PY'
import json, sys

with open(sys.argv[1], "r", encoding="utf-8") as f:
    data = json.load(f)

if not isinstance(data, list):
    raise SystemExit("Unexpected GitHub API response (repo/path may be private or missing)")

with open(sys.argv[2], "w", encoding="utf-8") as out:
    for item in data:
        if item.get("type") != "file":
            continue
        name = item.get("name", "")
        url = item.get("download_url")
        if not url:
            continue
        # Grab .sh scripts or extensionless script files
        if name.endswith(".sh") or "." not in name:
            cmd_name = name[:-3] if name.endswith(".sh") else name
            out.write(f"{cmd_name}\t{url}\n")
PY

if [ ! -s "$TMP_DIR/downloads.tsv" ]; then
    echo "[ERROR] No scripts found in unixdev/scripts."
    exit 1
fi

while IFS=$'\t' read -r cmd_name raw_url; do
    tmp_script="$TMP_DIR/$cmd_name"
    echo "[INFO] Downloading $cmd_name..."
    curl -fsSL "$raw_url" -o "$tmp_script"
    $SUDO install -m 0755 "$tmp_script" "$INSTALL_DIR/$cmd_name"
    echo "[INFO] Installed $INSTALL_DIR/$cmd_name"
done < "$TMP_DIR/downloads.tsv"

echo "[INFO] Done."
