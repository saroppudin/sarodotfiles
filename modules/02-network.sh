#!/usr/bin/env bash
# Firewall: internet Waydroid via LAN host, port AndroidMic, Tailscale.
set -euo pipefail
. "$(dirname "$0")/../lib/common.sh"

systemctl is-active --quiet firewalld || { warn "firewalld tidak aktif, mengaktifkan"; sudo systemctl enable --now firewalld; }

log "Waydroid: zone trusted untuk waydroid0 + forward + DHCP/DNS"
sudo firewall-cmd --permanent --zone=trusted --add-interface=waydroid0 || warn "waydroid0 belum ada (jalankan modul 01 dulu / sesi Waydroid)"
sudo firewall-cmd --permanent --zone=trusted --add-port=53/udp
sudo firewall-cmd --permanent --zone=trusted --add-port=67/udp
sudo firewall-cmd --permanent --zone=trusted --add-forward
echo 'net.ipv4.ip_forward = 1' | sudo tee /etc/sysctl.d/99-waydroid-forward.conf >/dev/null
sudo sysctl -q --system

log "AndroidMic: port ${ANDROIDMIC_PORT} (tcp+udp)"
sudo firewall-cmd --permanent --add-port="${ANDROIDMIC_PORT}/tcp"
sudo firewall-cmd --permanent --add-port="${ANDROIDMIC_PORT}/udp"

if ! command -v tailscale >/dev/null; then
  log "Memasang Tailscale"
  [ -f /etc/yum.repos.d/tailscale.repo ] || \
    sudo dnf config-manager addrepo --from-repofile=https://pkgs.tailscale.com/stable/fedora/tailscale.repo
  dnf_install tailscale
fi
sudo systemctl enable --now tailscaled
sudo firewall-cmd --permanent --zone=trusted --add-interface=tailscale0 || warn "tailscale0 belum ada"
sudo firewall-cmd --reload

if tailscale status >/dev/null 2>&1; then
  log "Tailscale sudah login"
elif [ -n "${TS_AUTHKEY:-}" ]; then
  sudo tailscale up --auth-key="$TS_AUTHKEY"
else
  warn "Tailscale belum login: jalankan 'sudo tailscale up' (atau export TS_AUTHKEY=... sebelum bootstrap)"
fi
