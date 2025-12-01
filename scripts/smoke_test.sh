#!/usr/bin/env bash
set -euo pipefail

# Basic smoke check for the Portuguese RP stack.
# - Validates shell script syntax for the starter utilities.
# - Ensures every resource has an fxmanifest for FiveM to load.

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR=$(cd "${SCRIPT_DIR}/.." && pwd)

# Validate shell scripts used to start and download artifacts
for script in "${ROOT_DIR}/scripts/start.sh" "${ROOT_DIR}/scripts/download_artifact.sh"; do
  if [[ -f "$script" ]]; then
    bash -n "$script"
    echo "[OK] Syntax check passed: ${script#$ROOT_DIR/}"
  else
    echo "[WARN] Missing script: ${script#$ROOT_DIR/}" >&2
  fi
done

# Confirm each resource directory has an fxmanifest.lua
missing=()
while IFS= read -r -d '' manifest; do
  : # consume existing manifests
  true
done < <(find "${ROOT_DIR}/resources" -name fxmanifest.lua -print0)

# detect directories without manifest (skip the scope folders like [jobs])
while IFS= read -r -d '' dir; do
  if [[ ! -f "$dir/fxmanifest.lua" ]]; then
    missing+=("${dir#$ROOT_DIR/}")
  fi
done < <(find "${ROOT_DIR}/resources" -mindepth 2 -maxdepth 2 -type d -print0)

if (( ${#missing[@]} > 0 )); then
  echo "[WARN] Resources missing fxmanifest.lua:" >&2
  for dir in "${missing[@]}"; do
    echo "  - $dir" >&2
  done
  exit 1
else
  echo "[OK] All resources contain fxmanifest.lua"
fi

# Quick confirmation for required ensures in resources.cfg
if [[ -f "${ROOT_DIR}/resources.cfg" ]]; then
  echo "[INFO] resources.cfg present"
else
  echo "[WARN] resources.cfg missing" >&2
  exit 1
fi

exit 0
