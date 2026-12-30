# SOA Scanner + AgentsDeck Drive — Paket Publik

Dua aplikasi dalam satu tempat, siap diunduh:

| Folder | Isi |
|---|---|
| `soa-scanner/SOAScanner-1.3.0.apk` | APK SOA Scanner v1.3.0 (Android 8.0+) |
| `agentsdeck-drive/agentsdeck-drive-src-8f49ec6.zip` | Source code AgentsDeck Drive (siap dijalankan) |
| `scripts/setup-oracle-drive.sh` | Skrip pasang Drive + Tailscale otomatis di VPS baru (Ubuntu 22.04/24.04, mis. Oracle Cloud Always Free) |

`SHA256SUMS` — checksum kedua berkas di atas.

## SOA Scanner

Aplikasi Android untuk operator toko: **Recek EDP** dan **Transfer Order**.
Unduh `SOAScanner-1.3.0.apk`, kirim ke HP, izinkan "Instal dari sumber tidak dikenal", lalu buka.

Kode sumber: https://github.com/dnyndra-sptra/soa-scanner
Riwayat versi & rilis lain: https://github.com/dnyndra-sptra/soa-scanner/releases

## AgentsDeck Drive

File manager pribadi berbasis web (Node.js, satu proses, satu folder data).

```bash
unzip agentsdeck-drive/agentsdeck-drive-src-8f49ec6.zip
cd agentsdeck-drive
npm install
npm start            # buka http://127.0.0.1:8090
```

Panduan lengkap (instalasi, autostart systemd, akses internet via domain/Tailscale, backup/restore):
lihat `README.md` di dalam zip, atau https://github.com/dnyndra-sptra/agentsdeck-drive

## Pindah ke VPS baru (Oracle Cloud Always Free)

1. Daftar https://www.oracle.com/cloud/free/ → pilih home region. Cek apakah **Indonesia North (Batam) `ap-batam-1`** muncul di formulir pendaftaran; kalau ada, pilih itu (terdekat). Kalau tidak ada / shape Always Free tidak tersedia, pilih **Singapore**. **Home region tidak bisa diganti setelah daftar** dan instance Always Free hanya bisa dibuat di home region.
2. Create Compute instance: image **Ubuntu 24.04**, shape **VM.Standard.A1.Flex** (Always Free: total 2 OCPU / 12 GB per akun, mis. 2 OCPU + 12 GB satu instance) — kalau muncul "Out of host capacity", coba shape **VM.Standard.E2.1.Micro** (1 GB RAM, cukup) atau ulangi beberapa kali / ganti Availability Domain (Batam hanya punya 1 AD).
3. Unduh private key SSH saat membuat instance (wajib disimpan).
4. Login: `ssh -i ~/kunci.key ubuntu@<IP-publik>` lalu jalankan sebagai root:
   ```bash
   sudo -i
   # opsional: pulihkan data Drive dulu
   # curl -LO <link arsip data-20261230.tar.gz dari repo privat vps-backup> && mv data-20261230.tar.gz /root/drive-data.tar.gz
   curl -fsSLO https://raw.githubusercontent.com/dnyndra-sptra/soa-drive-release/main/scripts/setup-oracle-drive.sh
   bash setup-oracle-drive.sh
   ```
5. Saat skrip meminta login Tailscale, ikuti URL-nya (atau pakai auth key). Setelah selesai, buka `https://<nama-mesin>.<tailnet>.ts.net` dari HP/laptop yang login Tailscale yang sama.
6. Di Oracle, tidak perlu membuka port apa pun — koneksi masuk lewat Tailscale (keluar).
