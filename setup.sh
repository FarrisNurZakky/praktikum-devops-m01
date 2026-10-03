#!/usr/bin/env bash
set -euo pipefail

APP_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$APP_DIR/lib/common.sh"

VENV_DIR="$APP_DIR/.venv"
PORT="${PORT:-5000}"

log_info "[1/5] Memeriksa prasyarat..."
require_cmd python3
require_cmd curl
port_is_free "$PORT" || die "port $PORT sudah dipakai proses lain"

log_info "[2/5] Menyiapkan virtual environment..."
if [[ ! -x "$VENV_DIR/bin/python" ]]; then
  python3 -m venv "$VENV_DIR" || die "gagal membuat venv"
else
  log_warn "venv sudah ada, dilewati"
fi

log_info "[3/5] Memasang dependensi..."
"$VENV_DIR/bin/python" -m pip install -q -r "$APP_DIR/requirements.txt" \
  || die "gagal memasang dependensi"

log_info "[4/5] Menjalankan aplikasi pada port $PORT..."
"$VENV_DIR/bin/python" "$APP_DIR/src/app.py" > /tmp/app-sentra.out 2>&1 &
APP_PID=$!
sleep 2

log_info "[5/5] Memeriksa endpoint /health..."
if curl -fsS "http://127.0.0.1:$PORT/health" > /dev/null; then
  log_info "Aplikasi berjalan (PID $APP_PID)"
else
  die "endpoint /health tidak merespons, lihat /tmp/app-sentra.out"
fi

wait "$APP_PID"
