#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

OUT="reports/performance_report_$(date +%Y%m%d_%H%M%S).txt"
mkdir -p reports

LOGS=( fx_start.log fx_start_clean.log fx_start_last100.log fxserver_run.log fxserver_run_clean.log fxserver_run_clean_full.log fxserver_run_clean_full2.log fxserver/run.log )

echo "=== PERFORMANCE REPORT ===" > "$OUT"
echo "Generated: $(date)" >> "$OUT"
echo >> "$OUT"

for f in "${LOGS[@]}"; do
  if [[ -f "$f" ]]; then
    echo "-- $f --" >> "$OUT"
    # Hitch warnings
    grep -E "hitch warning|server thread hitch" -i "$f" | tail -n 50 >> "$OUT" || echo "(no hitch warnings)" >> "$OUT"
    echo >> "$OUT"
    # Resource restarts
    grep -E "Restarting resource|stopping resource|started resource" -i "$f" | tail -n 50 >> "$OUT" || true
    echo >> "$OUT"
  fi
done

# Summaries
{
  echo "Recent hitch counts:";
  for f in "${LOGS[@]}"; do
    [[ -f "$f" ]] || continue
    printf "%s: %s\n" "$f" "$(grep -Ei "hitch warning|server thread hitch" "$f" | wc -l)"
  done
  echo
  echo "Recent restarts:";
  for f in "${LOGS[@]}"; do
    [[ -f "$f" ]] || continue
    printf "%s: %s\n" "$f" "$(grep -Ei "Restarting resource|stopping resource|started resource" "$f" | wc -l)"
  done
} >> "$OUT"

echo "[report] Generated $OUT"
