#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

TS=$(date +%Y%m%d_%H%M%S)
OUT="reports/security_audit_$TS.txt"

mkdir -p reports
{
  bash scripts/validate_ensures.sh || true
  echo
  bash scripts/scan_events.sh || true
} > "$OUT"

echo "[report] Generated $OUT"
