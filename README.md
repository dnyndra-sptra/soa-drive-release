# SOA Scanner + AgentsDeck Drive — Paket Publik

Dua aplikasi dalam satu tempat, siap diunduh:

| Folder | Isi |
|---|---|
| `soa-scanner/SOAScanner-1.3.0.apk` | APK SOA Scanner v1.3.0 (Android 8.0+) |
| `agentsdeck-drive/agentsdeck-drive-src-8f49ec6.zip` | Source code AgentsDeck Drive (siap dijalankan) |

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
