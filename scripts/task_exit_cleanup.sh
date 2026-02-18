#!/usr/bin/env bash
set -euo pipefail

# Clean stale test/debug processes spawned during task work.
PATTERNS=(
  "/home/hgkim/.local/bin/pytest"
  "PYTHONPATH=.. python - <<'PY'"
  "python -m pytest -s tests/api/test_places.py"
  "backend/tests/api/test_journal_sync.py"
)

for pattern in "${PATTERNS[@]}"; do
  pids="$(pgrep -f "$pattern" || true)"
  if [[ -n "$pids" ]]; then
    kill $pids || true
  fi
done

sleep 1
echo "Task-exit cleanup complete."
