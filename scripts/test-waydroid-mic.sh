#!/usr/bin/env bash
# Cek apakah stream mic Waydroid tersambung ke virtual_mic.
# Jalankan SAAT aplikasi di Waydroid sedang merekam.
echo "Default source : $(pactl get-default-source)"
echo
echo "--- Source ---";  pactl list short sources
echo
echo "--- Koneksi (pw-link) ---"
pw-link -l | grep -iE -B1 -A3 'virtual_mic|waydroid|android' || echo "(tidak ada koneksi Waydroid terdeteksi)"
echo
echo "Tone uji ke mic virtual:"
echo "  pw-play --target virtual_mic /usr/share/sounds/alsa/Front_Center.wav"
