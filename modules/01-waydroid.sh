#!/usr/bin/env bash
# Waydroid + GApps + translation arm64 (libndk/libhoudini) via waydroid_script.
set -euo pipefail
. "$(dirname "$0")/../lib/common.sh"

log "Memasang paket"
dnf_install waydroid lzip git python3 python3-pip

if [ ! -f /var/lib/waydroid/waydroid.cfg ]; then
  log "waydroid init (image vanilla; GApps ditambahkan oleh waydroid_script)"
  sudo waydroid init
else
  log "Waydroid sudah di-init, dilewati"
fi
sudo systemctl enable --now waydroid-container

SDIR="${WAYDROID_SCRIPT_DIR:-$HOME/.local/share/waydroid_script}"
if [ -d "$SDIR/.git" ]; then
  git -C "$SDIR" pull --ff-only
else
  git clone https://github.com/casualsnek/waydroid_script "$SDIR"
fi
python3 -m venv "$SDIR/venv"
"$SDIR/venv/bin/pip" install -q -r "$SDIR/requirements.txt"

if [ -n "${WAYDROID_TRANSLATION:-}" ]; then
  TR="$WAYDROID_TRANSLATION"
elif grep -qi 'AuthenticAMD' /proc/cpuinfo; then
  TR=libndk
else
  TR=libhoudini
fi
log "Translation arm64: $TR"

MARK=/var/lib/waydroid/.dotfiles-extras-done
if [ -f "$MARK" ]; then
  log "GApps + $TR sudah terpasang sebelumnya (hapus $MARK untuk mengulang)"
else
  log "Menjalankan sesi Waydroid (butuh sesi Wayland aktif) ..."
  (waydroid session start >/dev/null 2>&1 &)
  sleep 20
  sudo "$SDIR/venv/bin/python3" "$SDIR/main.py" install gapps
  sudo "$SDIR/venv/bin/python3" "$SDIR/main.py" install "$TR"
  waydroid session stop || true
  sudo systemctl restart waydroid-container
  sudo touch "$MARK"
fi

cat <<MSG

Langkah manual (sekali saja):
  1) waydroid show-full-ui         # boot pertama
  2) Sertifikasi Play Store: sudo $SDIR/venv/bin/python3 $SDIR/main.py certified
     lalu daftarkan Android ID di https://www.google.com/android/uncertified
MSG
