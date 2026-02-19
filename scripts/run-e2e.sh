#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"

export JWT_SECRET_KEY="${JWT_SECRET_KEY:-test-secret-key}"
export DATABASE_URL="${DATABASE_URL:-sqlite:///$BACKEND_DIR/design_note_pilot.db}"
export E2E_BASE_URL="${E2E_BASE_URL:-http://127.0.0.1:5173}"
export E2E_BACKEND_URL="${E2E_BACKEND_URL:-http://127.0.0.1:8000}"

cleanup() {
  if [[ -n "${BACKEND_PID:-}" ]]; then
    kill "$BACKEND_PID" >/dev/null 2>&1 || true
  fi
  if [[ -n "${FRONTEND_PID:-}" ]]; then
    kill "$FRONTEND_PID" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

cd "$ROOT_DIR"

cd "$BACKEND_DIR"
PYTHONPATH=.. python -c "from backend.app.db.session import Base, engine; import backend.app.models.domain; Base.metadata.create_all(bind=engine)"
nohup python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 >/tmp/design-note-e2e-backend.log 2>&1 &
BACKEND_PID=$!
echo "$BACKEND_PID" >/tmp/design-note-e2e-backend.pid

sleep 3
mkdir -p "$ROOT_DIR/output/playwright/phase-4"
cd "$ROOT_DIR"
NODE_PATH="$(npm root -g)" node "$ROOT_DIR/e2e/run-pilot-e2e.cjs"
