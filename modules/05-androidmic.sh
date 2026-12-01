#!/usr/bin/env bash
# AndroidMic (AppImage) + entri launcher.
set -euo pipefail
. "$(dirname "$0")/../lib/common.sh"

dnf_install fuse-libs curl desktop-file-utils

VER="${ANDROIDMIC_VERSION:-}"
if [ -z "$VER" ]; then
  VER=$(curl -sI https://github.com/teamclouday/AndroidMic/releases/latest \
        | grep -i '^location' | sed 's#.*/tag/##' | tr -d '\r\n')
fi
[ -n "$VER" ] || die "Gagal menentukan versi AndroidMic"
log "AndroidMic versi $VER"

DIR="$HOME/.local/opt/AndroidMic"
APP="$DIR/AndroidMic.AppImage"
mkdir -p "$DIR"
if [ ! -f "$DIR/.version" ] || [ "$(cat "$DIR/.version")" != "$VER" ]; then
  curl -L --fail -o "$APP" \
    "https://github.com/teamclouday/AndroidMic/releases/download/${VER}/android-mic_${VER}_x86_64.AppImage"
  chmod +x "$APP"
  echo "$VER" > "$DIR/.version"
fi

# ikon: coba ekstrak dari AppImage, jika gagal pakai ikon mikrofon bawaan tema
ICON="audio-input-microphone"
TMP=$(mktemp -d)
if ( cd "$TMP" && "$APP" --appimage-extract >/dev/null 2>&1 ); then
  PNG=$(find "$TMP/squashfs-root" -maxdepth 1 \( -name '*.png' -o -name '.DirIcon' \) | head -1 || true)
  if [ -n "$PNG" ]; then cp -L "$PNG" "$DIR/icon.png"; ICON="$DIR/icon.png"; fi
fi
rm -rf "$TMP"

mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/android-mic.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=AndroidMic
Comment=Pakai HP Android sebagai mikrofon
Exec=env ${ANDROIDMIC_ENV:-} $APP
Icon=$ICON
Terminal=false
Categories=AudioVideo;Audio;
DESK
update-desktop-database "$HOME/.local/share/applications" || true
log "Launcher dibuat: AndroidMic (port ${ANDROIDMIC_PORT} sudah diatur di modul 02)"
