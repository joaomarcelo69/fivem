#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== EVENT SCAN REPORT ==="
# Scan for ESX events usage which may be incompatible or risky under QB-Core
patterns=(
  "RegisterNetEvent\(['\"]esx[:_]"
  "RegisterServerEvent\(['\"]esx[:_]"
  "AddEventHandler\(['\"]esx[:_]"
  "TriggerServerEvent\(['\"]esx[:_]"
  "TriggerEvent\(['\"]esx[:_]"
)

for pat in "${patterns[@]}"; do
  echo "-- Pattern: $pat"
  grep -RInE "$pat" -- */* 2>/dev/null || echo "(none)"
  echo
done

# Also scan for commonly abused natives (server-side) to review
echo "-- Potentially sensitive natives (server) --"
egrep -RIn "GiveWeaponToPed|AddExplosion|SetPedArmor|SetEntityInvincible" resources fxserver 2>/dev/null || echo "(none)"

exit 0
