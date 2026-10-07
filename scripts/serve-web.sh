#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WEB_DIR="$ROOT_DIR/mobile/build/web"
PORT="${1:-5173}"
HOST="${HOST:-127.0.0.1}"

if [ ! -d "$WEB_DIR" ]; then
  echo "error: built web output not found at $WEB_DIR" >&2
  echo "run this first:" >&2
  echo "  cd $ROOT_DIR/mobile && ~/development/flutter/bin/flutter build web" >&2
  exit 1
fi

cd "$WEB_DIR"
echo "serving $WEB_DIR at http://$HOST:$PORT"
exec python3 -m http.server "$PORT" --bind "$HOST"
