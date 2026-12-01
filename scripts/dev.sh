#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
API_DIR="$ROOT_DIR/apps/api"
WEB_DIR="$ROOT_DIR/apps/web"

if [ -x "$API_DIR/venv/bin/python" ]; then
  PYTHON="$API_DIR/venv/bin/python"
elif [ -x "$API_DIR/venv/Scripts/python.exe" ]; then
  PYTHON="$API_DIR/venv/Scripts/python.exe"
else
  PYTHON="python3"
fi

# Terminate both child server processes together on Ctrl-C or shell exit.
cleanup() {
  trap - EXIT INT TERM
  kill 0 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo "Starting Quello API (http://localhost:8000) and Web (http://localhost:3000)..."
(cd "$API_DIR" && "$PYTHON" -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000) &
(cd "$WEB_DIR" && npm run dev) &

wait
