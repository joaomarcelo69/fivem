#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PACKAGE_DIR="fivem_release"
PACKAGE_NAME="fivem_release_$(date +%Y%m%d%H%M%S).zip"

rm -rf "$PACKAGE_DIR"
mkdir -p "$PACKAGE_DIR"

rsync -a --delete \
  --exclude "_backup_resources_*" \
  --exclude ".git" \
  --exclude ".github" \
  --exclude "*.log" \
  --exclude "node_modules" \
  --exclude "*.zip" \
  ./ "$PACKAGE_DIR/"

cd "$PACKAGE_DIR"
zip -r "../$PACKAGE_NAME" . >/dev/null
cd ..
rm -rf "$PACKAGE_DIR"

echo "Pacote gerado: $PACKAGE_NAME"
