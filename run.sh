#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PYTHON_BIN=""
if [[ "$(uname -m)" == "arm64" && -x "/opt/homebrew/bin/python3.12" ]]; then
  PYTHON_BIN="/opt/homebrew/bin/python3.12"
fi

for candidate in python3.12 python3.11 python3.10 python3 python; do
  if [[ -n "$PYTHON_BIN" ]]; then
    break
  fi
  if command -v "$candidate" >/dev/null 2>&1; then
    PYTHON_BIN="$candidate"
    break
  fi
done

if [[ -z "$PYTHON_BIN" ]]; then
  echo "No Python interpreter found. Please install Python 3.10+." >&2
  exit 1
fi

if [[ -d ".venv" ]]; then
  if ! .venv/bin/python -V >/dev/null 2>&1; then
    echo "Existing .venv is not usable on this machine. Recreating..."
    rm -rf .venv
  elif [[ "$(uname -m)" == "arm64" ]] && \
       ! .venv/bin/python -c 'import platform, sys; sys.exit(platform.machine() != "arm64")'; then
    echo "Existing .venv uses Intel Python. Recreating it with Apple Silicon Python..."
    rm -rf .venv
  fi
fi

if [[ ! -d ".venv" ]]; then
  "$PYTHON_BIN" -m venv .venv
fi

.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install -r python-requirements.txt

.venv/bin/python -m flet.cli run src/main.py
