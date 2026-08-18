#!/usr/bin/env bash
# Idempotent repository bootstrap for the GoogleImageSpider Scrapy project.
# Creates/refreshes a virtualenv and installs pinned Python dependencies.
set -euo pipefail

cd "$(dirname "$0")/.."

VENV_DIR="${GIS_VENV_DIR:-.venv}"

if [ ! -x "$VENV_DIR/bin/python" ]; then
  echo "[install] Creating virtualenv at $VENV_DIR"
  python3 -m venv "$VENV_DIR"
fi

echo "[install] Upgrading pip"
"$VENV_DIR/bin/pip" install --upgrade pip >/dev/null

echo "[install] Installing pinned dependencies"
"$VENV_DIR/bin/pip" install -r requirements.txt

echo "[install] Verifying the Scrapy project loads"
"$VENV_DIR/bin/scrapy" list

echo "[install] Done"
