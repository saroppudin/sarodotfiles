# setup-dotfiles-linux

Mengembalikan konfigurasi Fedora COSMIC (mic virtual, routing audio, AndroidMic, Waydroid) setelah install ulang.

## Pakai setelah install ulang

```bash
sudo dnf install -y git
git clone <URL-REPO-INI> ~/setup-dotfiles-linux
cd ~/setup-dotfiles-linux
./bootstrap.sh            # semua modul
./bootstrap.sh 03 05      # hanya modul tertentu
```

## Modul (urutan jalan)

| Modul | Fungsi |
|---|---|
| 01-waydroid | Waydroid, GApps, translation arm64 (libndk di AMD, libhoudini di Intel) |
| 02-network | Internet Waydroid via LAN, port AndroidMic (54345), Tailscale |
| 03-virtual-mic | Source `virtual_mic` PipeWire sebagai default |
| 04-qpwgraph | qpwgraph + autostart dengan patchbay |
| 05-androidmic | AndroidMic AppImage + launcher |

Atur variabel di `config.env`. Rahasia (mis. `TS_AUTHKEY`) cukup di-export saat menjalankan, jangan di-commit.

## Langkah manual yang tak bisa diotomatisasi

1. `waydroid show-full-ui` sekali; sertifikasi Play Store (lihat output modul 01).
2. `sudo tailscale up` (login lewat browser) bila tidak memakai `TS_AUTHKEY`.
3. Patchbay qpwgraph: buka qpwgraph, sambungkan output AndroidMic ke `virtual_mic`, lalu
   Patchbay > Save ke `config/qpwgraph/android-mic.qpwgraph`, commit, dan jalankan `./bootstrap.sh 04`.
   (Cek opsi `qpwgraph --help`; skrip memakai `-m -a`.)
4. Uji mic Waydroid: `scripts/test-waydroid-mic.sh` saat aplikasi Waydroid sedang merekam.

## Catatan

- Port 54345 dibuka TCP+UDP; setelah protokolnya dipastikan, tutup yang tak perlu di `modules/02-network.sh`.
- Jika AndroidMic gagal tampil di Wayland, isi `ANDROIDMIC_ENV=GDK_BACKEND=x11` di `config.env`.
- Disarankan juga Btrfs snapshot (snapper/btrfs-assistant) sebelum eksperimen besar.
