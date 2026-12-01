#!/usr/bin/env bash
# Pemakaian:
#   ./bootstrap.sh                 # semua modul sesuai urutan
#   ./bootstrap.sh 03 05           # hanya modul tertentu (awalan nomor)
#   ./bootstrap.sh --list
set -euo pipefail
cd "$(dirname "$0")"

mapfile -t ALL < <(ls modules/*.sh | sort)

if [ "${1:-}" = "--list" ]; then printf '%s\n' "${ALL[@]}"; exit 0; fi

if [ "$#" -gt 0 ]; then
  SEL=()
  for p in "$@"; do
    m=$(printf '%s\n' "${ALL[@]}" | grep "modules/${p}" | head -1 || true)
    [ -n "$m" ] || { echo "Modul '$p' tidak ditemukan"; exit 1; }
    SEL+=("$m")
  done
else
  SEL=("${ALL[@]}")
fi

for m in "${SEL[@]}"; do
  echo; echo "=== $m ==="
  bash "$m"
done
echo; echo "Selesai. Lihat README.md untuk langkah manual yang tersisa."
