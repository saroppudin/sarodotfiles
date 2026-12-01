#!/usr/bin/env bash
# Fungsi bersama untuk semua modul.
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export REPO_DIR

log()  { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || die "Jalankan sebagai user biasa (sudo dipanggil seperlunya)."

# shellcheck disable=SC1091
[ -f "$REPO_DIR/config.env" ] && . "$REPO_DIR/config.env"
: "${ANDROIDMIC_PORT:=54345}"

dnf_install() { sudo dnf install -y "$@"; }

# link_config <sumber di repo> <tujuan>  (symlink, idempoten)
link_config() {
  mkdir -p "$(dirname "$2")"
  ln -sfn "$1" "$2"
  log "link: $2 -> $1"
}
