#!/bin/bash -e
# Quick install: download mikrotik-chr-installer.sh from this repository and run it
# fully automatically - no confirmation, no manual steps.
# The installer itself checks/installs missing packages, downloads the CHR image
# from this repo's Releases, writes it to the system disk and reboots.

URL="https://raw.githubusercontent.com/abessi69/Install-MikroTik-CHR-P-unlimited-on-VPS/main/mikrotik-chr-installer.sh"
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT

if command -v curl >/dev/null 2>&1; then
  curl -fsSL -o "$TMP" "$URL"
elif command -v wget >/dev/null 2>&1; then
  wget -q -O "$TMP" "$URL"
elif command -v python3 >/dev/null 2>&1; then
  python3 -c "import sys,urllib.request; urllib.request.urlretrieve(sys.argv[1], sys.argv[2])" "$URL" "$TMP"
else
  echo "Need curl, wget or python3 to download the installer." >&2
  exit 1
fi

bash "$TMP" "$@"
