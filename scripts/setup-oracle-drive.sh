#!/usr/bin/env bash
# Pasang AgentsDeck Drive + Tailscale di Ubuntu 22.04/24.04 yang masih bersih
# (Oracle Cloud Always Free / VPS lain). Jalankan sebagai root:
#   bash setup-oracle-drive.sh
# Opsional: pulihkan data lama lebih dulu, taruh arsipnya di /root/drive-data.tar.gz
set -euo pipefail

APP_DIR=/opt/agentsdeck-drive
DRIVE_USER=drive
DATA_TAR=${DATA_TAR:-/root/drive-data.tar.gz}

echo "== 1/6 Paket dasar"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get install -y git curl ca-certificates unzip ffmpeg

echo "== 2/6 Node.js 24 (Drive butuh >= 24.7)"
if ! node -v 2>/dev/null | grep -qE '^v(2[4-9]|[3-9][0-9])\.'; then
  curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
  apt-get install -y nodejs
fi
node -v
npm -v

echo "== 3/6 User $DRIVE_USER dan aplikasi"
id -u "$DRIVE_USER" >/dev/null 2>&1 || useradd --system --create-home --shell /usr/sbin/nologin "$DRIVE_USER"
if [ ! -d "$APP_DIR/.git" ]; then
  git clone https://github.com/dnyndra-sptra/agentsdeck-drive.git "$APP_DIR"
else
  git -C "$APP_DIR" pull --ff-only
fi
cd "$APP_DIR"
npm install --omit=dev

echo "== 4/6 Data lama (kalau ada)"
if [ -f "$DATA_TAR" ]; then
  if [ -d "$APP_DIR/data/drive.db" ] || [ -f "$APP_DIR/data/drive.db" ]; then
    echo "  data/ sudah ada — arsip TIDAK ditimpa. Pindahkan manual bila perlu."
  else
    tar xzf "$DATA_TAR" -C "$APP_DIR"
    echo "  data dipulihkan dari $DATA_TAR"
  fi
else
  echo "  $DATA_TAR tidak ada — mulai dengan data kosong (sandi awal dibuat otomatis)."
fi
chown -R "$DRIVE_USER":"$DRIVE_USER" "$APP_DIR"

echo "== 5/6 Layanan systemd"
NODE_BIN=$(command -v node)
cat > /etc/systemd/system/agentsdrive.service <<EOF
[Unit]
Description=AgentsDeck Drive (personal web file manager)
After=network.target

[Service]
Type=simple
User=$DRIVE_USER
Group=$DRIVE_USER
WorkingDirectory=$APP_DIR
Environment=NODE_ENV=production
Environment=DRIVE_ROOT=$APP_DIR
Environment=DRIVE_WEB=$APP_DIR/web/dist
Environment=PORT=8090
Environment=HOST=127.0.0.1
Environment=FFMPEG=/usr/bin/ffmpeg
ExecStart=$NODE_BIN server/index.js
Restart=always
RestartSec=2
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full
ReadWritePaths=$APP_DIR/data

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now agentsdrive
sleep 2
systemctl --no-pager --lines=5 status agentsdrive || true
curl -s -o /dev/null -w "  cek lokal http://127.0.0.1:8090 -> HTTP %{http_code}\n" http://127.0.0.1:8090/ || true

echo "== 6/6 Tailscale (akses dari HP/laptop tanpa buka port)"
if ! command -v tailscale >/dev/null; then
  curl -fsSL https://tailscale.com/install.sh | sh
fi
systemctl enable --now tailscaled
if ! tailscale status >/dev/null 2>&1; then
  echo "  Login Tailscale — ikuti URL yang muncul di bawah, atau pakai auth key:"
  echo "  (bila tidak interaktif: tailscale up --authkey=tskey-auth-XXXX)"
  tailscale up --hostname=agentsdrive-oracle || true
fi
tailscale serve --bg 8090 || true
echo
echo "Selesai. Buka salah satu:"
echo "  - http://127.0.0.1:8090 (di server ini)"
tailscale status --json 2>/dev/null | grep -oE '"DNSName":"[^"]+"' | head -1 | sed 's/.*"DNSName":"\(.*\)\."}/\1/' | awk '{print "  - https://" $1 ".<tailnet>.ts.net  (dari perangkat lain yang login Tailscale yang sama)"}'
echo "  Sandi awal (kalau data kosong): cat $APP_DIR/data/initial-password.txt"
