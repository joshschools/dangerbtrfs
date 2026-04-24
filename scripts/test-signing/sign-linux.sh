#!/usr/bin/env bash
# Sign a PE/.sys (or similar) with a locally generated key using osslsigncode.
# Install: Fedora/RHEL: dnf install osslsigncode openssl
# Usage:
#   ./sign-linux.sh /path/to/btrfs.sys
# Optional env:
#   PFX_PASS   password for generated PFX (default: testsign)

set -euo pipefail

IN="${1:-}"
if [[ -z "$IN" || ! -f "$IN" ]]; then
  echo "usage: $0 <path-to-btrfs.sys>" >&2
  exit 1
fi

command -v openssl >/dev/null || { echo "openssl not found" >&2; exit 1; }
command -v osslsigncode >/dev/null || { echo "osslsigncode not found (try: dnf install osslsigncode)" >&2; exit 1; }

PASS="${PFX_PASS:-testsign}"
WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

KEY="$WORKDIR/key.pem"
CRT="$WORKDIR/cert.pem"
PFX="$WORKDIR/cert.pfx"
OUT="$WORKDIR/$(basename "$IN").signed"

openssl req -new -newkey rsa:2048 -nodes -keyout "$KEY" -x509 -days 3650 \
  -subj "/CN=WinBtrfs Linux test sign/" -out "$CRT"
openssl pkcs12 -export -out "$PFX" -inkey "$KEY" -in "$CRT" -password "pass:$PASS"

osslsigncode sign -pkcs12 "$PFX" -pass "$PASS" -n "WinBtrfs test" -i "https://localhost" \
  -in "$IN" -out "$OUT"

cp -f "$OUT" "$IN"
echo "Signed in-place: $IN"
echo "Copy to Windows, enable test signing (bcdedit /set testsigning ON), reboot, then install."
