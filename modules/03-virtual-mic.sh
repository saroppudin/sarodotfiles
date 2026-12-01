#!/usr/bin/env bash
# Mic virtual PipeWire sebagai default source (untuk host dan Waydroid).
set -euo pipefail
. "$(dirname "$0")/../lib/common.sh"

dnf_install pipewire-utils pulseaudio-utils
link_config "$REPO_DIR/config/pipewire/pipewire.conf.d/10-virtual-mic.conf" \
            "$HOME/.config/pipewire/pipewire.conf.d/10-virtual-mic.conf"

log "Restart PipeWire"
systemctl --user restart pipewire pipewire-pulse wireplumber
sleep 3

if pactl list short sources | grep -q 'virtual_mic'; then
  pactl set-default-source virtual_mic
  log "Default source: $(pactl get-default-source)"
else
  die "Node virtual_mic tidak muncul. Cek: pw-cli ls Node | grep virtual_mic"
fi
log "Uji dengan: scripts/test-waydroid-mic.sh"
