# Panduan: Hidupkan Drive di Oracle Cloud (tanpa agent)

Panduan ini bisa dijalankan sendiri kapan pun. Semua yang dibutuhkan ada di repo
`dnyndra-sptra/soa-drive-release` (publik) dan `dnyndra-sptra/vps-backup` (privat).

Status terakhir (30 Des 2026): pendaftaran Oracle Cloud Free Tier gagal di langkah
terakhir ("unable to complete your sign up") meski kartu terverifikasi. Ticket support
dibuat: **261230-000972**, balasan lewat email dnyndra.sptra@gmail.com.

---

## 0. Yang perlu disiapkan

- Akun Oracle Cloud yang sudah jadi (jika ticket disetujui, ikuti email dari Oracle:
  biasanya diminta setel sandi / login di <https://cloud.oracle.com>, region Singapore).
- **Private key SSH** (file `.key` yang diunduh saat membuat VM) — simpan di HP/laptop.
- File **`data-20261230.tar.gz`** (data Drive 3.8 MB): ada di chat Telegram ini, atau
  unduh dari repo privat `dnyndra-sptra/vps-backup` → `agentsdeck-drive/`.
- Aplikasi **Tailscale** di HP/laptop (Play Store / App Store), login dengan akun Google
  (atau akun apa pun — cukup satu akun yang sama).

## 1. Buat VM di Oracle Console

1. Login <https://cloud.oracle.com> → menu ☰ → **Compute → Instances → Create instance**.
2. Isi:
   - **Name:** `agentsdrive`
   - **Placement:** biarkan Availability Domain apa pun yang ada.
   - **Image:** **Ubuntu 24.04** (Canonical Ubuntu, pilih versi terbaru 24.04).
   - **Shape:** *Ampere → VM.Standard.A1.Flex*, OCPU **2**, memory **12 GB**
     (masih dalam kuota Always Free). Kalau muncul *"Out of host capacity"* → ganti shape
     ke *Specialty → VM.Standard.E2.1.Micro* (1 GB RAM — cukup untuk Drive).
   - **Boot volume:** 50 GB (default).
   - **SSH keys:** pilih **Generate a key pair for me** → **Download private key** (dan
     public key bila diunduh). Simpan file `.key` itu di laptop.
   - **Networking:** biarkan default (Create new VCN, Assign a public IPv4 address).
3. Klik **Create**. Tunggu statusnya **Running** (1–3 menit). Catat **Public IP address**.

## 2. Masuk ke VM

Di laptop (atau Termux di HP, `pkg install openssh`):

```bash
chmod 600 kunci.key
ssh -i kunci.key ubuntu@<PUBLIC_IP>
```
Kalau ditanya *Are you sure you want to continue connecting?* → ketik `yes`.
Di dalam VM langsung jadi root: `sudo -i`.

## 3. Kirim file data Drive ke VM

**Dari laptop** (terminal terpisah, file `data-20261230.tar.gz` di folder Downloads):

```bash
scp -i kunci.key data-20261230.tar.gz ubuntu@<PUBLIC_IP>:/tmp/
```
Lalu di sesi SSH VM jalankan: `mv /tmp/data-20261230.tar.gz /root/drive-data.tar.gz`

**Dari HP (Termux):**

```bash
pkg install openssh curl
cd ~/storage/downloads          # bila Termux diberi akses storage (termux-setup-storage)
scp -i kunci.key data-20261230.tar.gz ubuntu@<PUBLIC_IP>:/tmp/
ssh -i kunci.key ubuntu@<PUBLIC_IP> "sudo mv /tmp/data-20261230.tar.gz /root/drive-data.tar.gz"
```

(Kalau langkah ini ribet, lewati saja — Drive akan mulai dengan data kosong dan
sandi awal baru; semua file lama tetap aman di repo privat.)

## 4. Jalankan skrip pemasangan

Di dalam VM sebagai root:

```bash
curl -fsSLO https://raw.githubusercontent.com/dnyndra-sptra/soa-drive-release/main/scripts/setup-oracle-drive.sh
bash setup-oracle-drive.sh
```

Skrip otomatis: install Node 24 + git + ffmpeg → clone repo Drive → `npm install --omit=dev`
→ ekstrak `drive-data.tar.gz` (kalau ada) → buat service systemd `agentsdrive`
(auto-start & restart) → install Tailscale → `tailscale serve` ke port 8090.

## 5. Login Tailscale

Waktu skrip menjalankan `tailscale up`, akan muncul URL panjang `https://login.tailscale.com/a/...`.

1. Buka URL itu di HP/laptop → login (Google/GitHub/email) → **Connect/Authorize**.
2. Install **Tailscale** di HP/laptop yang sama, login akun yang sama.
3. Cek di VM: `tailscale serve status` → muncul `https://agentsdrive-oracle.<tailnet>.ts.net`.
4. Buka URL itu di HP/laptop → halaman login Drive muncul. Sandi:
   `cat /opt/agentsdeck-drive/data/initial-password.txt` (kalau data lama dipulihkan,
   pakai sandi lama Drive).

## 6. Cek beres

- Di VM: `systemctl status agentsdrive` → harus `active (running)`.
- `curl -I http://127.0.0.1:8090` → HTTP 200/302/401.
- Dari HP dengan Tailscale menyala: buka URL `.ts.net`.

## 7. Kalau ada masalah

- `tailscale serve status` kosong → jalankan ulang `tailscale serve --bg 8090`.
- Lupa sandi / reset 2FA → di VM:
  `cd /opt/agentsdeck-drive && sudo -u drive node server/cli.js --help`
- Melihat log: `journalctl -u agentsdrive -f`
- Ulangi skrip pemasangan aman: data di `/opt/agentsdeck-drive/data` tidak ditimpa
  (skrip mengecek `drive.db` sudah ada).
- Drive tidak boleh diakses dari HP → pastikan Tailscale di HP statusnya *Connected*.

## 8. Kalau Oracle tetap menolak pendaftaran

Alternatif gratis tanpa kartu: jalankan Drive di HP Android via Termux:

```bash
pkg install nodejs-lts git
git clone https://github.com/dnyndra-sptra/agentsdeck-drive ~/agentsdeck-drive
cd ~/agentsdeck-drive && npm install --omit=dev && npm start
```
Lalu install Tailscale di HP yang sama, dan di Termux: `tailscale serve --bg 8090`
(butuh `tailscale` dari paket Termux/paket resmi). Data taruh di `~/agentsdeck-drive/data`
dengan mengekstrak `data-20261230.tar.gz` ke folder itu.
