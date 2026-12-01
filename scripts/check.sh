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

echo "==> API lint (flake8)"
(cd "$API_DIR" && "$PYTHON" -m flake8 app/ --select=F,E9)

echo "==> API tests (pytest)"
(cd "$API_DIR" && "$PYTHON" -m pytest -q)

echo "==> Web lint (eslint)"
(cd "$WEB_DIR" && npm run lint)

echo "==> Web typecheck (tsc)"
(cd "$WEB_DIR" && npx tsc --noEmit)

echo "All verification gates passed."
