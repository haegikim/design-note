#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE="${1:-chrome}"

echo "=========================================="
echo "  Design Note - Local Development Runner  "
echo "=========================================="

# 1. Start FastAPI Backend if not already running
if curl -s http://127.0.0.1:8000/health >/dev/null 2>&1; then
    echo "✓ Backend is already running at http://127.0.0.1:8000"
else
    echo "Starting backend server on http://127.0.0.1:8000..."
    cd "$ROOT_DIR/backend"
    if [ -f "$ROOT_DIR/backend/.venv/bin/activate" ]; then
        source "$ROOT_DIR/backend/.venv/bin/activate"
    fi
    export JWT_SECRET_KEY="local-dev-secret-key"
    export DATABASE_URL="sqlite:///./design_note_local.db"
    python -c "from app.db.session import Base, engine; import app.models.domain; Base.metadata.create_all(bind=engine)"
    PYTHONPATH=.. uvicorn app.main:app --host 127.0.0.1 --port 8000 &
    BACKEND_PID=$!


    
    # Wait for backend health check
    for i in {1..30}; do
        if curl -s http://127.0.0.1:8000/health >/dev/null 2>&1; then
            echo "✓ Backend ready!"
            break
        fi
        sleep 0.5
    done
fi

# 2. Launch Flutter App
echo "Launching Flutter app on device: $DEVICE..."
cd "$ROOT_DIR/mobile"

if [[ "$DEVICE" == "chrome" || "$DEVICE" == "web-server" ]]; then
    echo "✓ App URL: http://127.0.0.1:3000"
    flutter run -d "$DEVICE" --web-port=3000 --web-hostname=127.0.0.1 --dart-define=API_BASE_URL=http://127.0.0.1:8000
else
    flutter run -d "$DEVICE" --dart-define=API_BASE_URL=http://127.0.0.1:8000
fi

