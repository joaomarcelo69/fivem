#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$ROOT_DIR/_backup_resources_"
TARGET_DIR="$ROOT_DIR/resources"

if [[ ! -d "$BACKUP_DIR" ]]; then
  echo "[sync] Backup directory not found: $BACKUP_DIR"
  exit 0
fi

mkdir -p "$TARGET_DIR"

sync_one() {
  local name="$1"
  if [[ -d "$BACKUP_DIR/$name" && ! -d "$TARGET_DIR/$name" ]]; then
    echo "[sync] Restoring missing resource: $name"
    cp -a "$BACKUP_DIR/$name" "$TARGET_DIR/"
  fi
}

# Known critical resources to restore if missing
sync_one "oxmysql"

echo "[sync] Done."
