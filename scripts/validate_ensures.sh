#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

CFG="server.cfg"
if [[ ! -f "$CFG" ]]; then echo "server.cfg not found"; exit 1; fi

missing=()
found=()

while read -r res; do
  [[ -z "$res" ]] && continue
  if [[ -f "resources/$res/fxmanifest.lua" || -f "fxserver/resources/$res/fxmanifest.lua" ]]; then
    found+=("$res")
  else
    missing+=("$res")
  fi
done < <(grep -E '^\s*ensure\s+' "$CFG" | awk '{print $2}')

echo "=== ENSURE VALIDATION REPORT ==="
printf 'Total ensures: %d\n' $(grep -E '^\s*ensure\s+' "$CFG" | wc -l)
printf 'Found: %d\n' ${#found[@]}
printf 'Missing: %d\n' ${#missing[@]}

if (( ${#missing[@]} > 0 )); then
  echo "-- Missing resources --"
  for m in "${missing[@]}"; do echo "$m"; done
fi

exit 0
