#!/usr/bin/env bash
set -uo pipefail

DEST_DIR="$HOME/.local/share/v2rayN/bin"

declare -A PRIMARY=(
  [geosite.dat]="https://github.com/hydraponique/roscomvpn-geosite/releases/latest/download/geosite.dat"
  [geoip.dat]="https://github.com/hydraponique/roscomvpn-geoip/releases/latest/download/geoip.dat"
)
declare -A FALLBACK=(
  [geosite.dat]="https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/geosite.dat"
  [geoip.dat]="https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip/release/geoip.dat"
)

mkdir -p "$DEST_DIR"

for name in "${!PRIMARY[@]}"; do
  dest="$DEST_DIR/$name"
  tmp="$dest.tmp"

  if curl -fsSL -o "$tmp" "${PRIMARY[$name]}" || curl -fsSL -o "$tmp" "${FALLBACK[$name]}"; then
    mv -f "$tmp" "$dest"
    echo "$name: Downloaded OK"
  else
    rm -f "$tmp"
    echo "$name: Failed"
  fi
done
