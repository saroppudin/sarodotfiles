#!/usr/bin/env bash
# qpwgraph + patchbay otomatis saat login.
set -euo pipefail
. "$(dirname "$0")/../lib/common.sh"

dnf_install qpwgraph
PB="$REPO_DIR/config/qpwgraph/android-mic.qpwgraph"

mkdir -p "$HOME/.config/autostart"
if [ -f "$PB" ]; then
  EXEC="qpwgraph -m -a $PB"
else
  warn "Patchbay belum ada: $PB"
  warn "Buka qpwgraph, buat koneksi, lalu Patchbay > Save ke path di atas, dan jalankan modul ini lagi."
  EXEC="qpwgraph -m"
fi

cat > "$HOME/.config/autostart/qpwgraph.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=qpwgraph (AndroidMic patchbay)
Exec=$EXEC
X-GNOME-Autostart-enabled=true
DESK
log "Autostart: $EXEC"
