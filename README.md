# Design Note

A mobile journaling app for industrial design students to build a daily observation habit.

## Project Structure
- `mobile/`: Flutter application (Feature-first architecture)
- `backend/`: FastAPI backend (Python 3.11)
- `docs/`: Design and planning documentation

## Getting Started

### Backend (FastAPI)
1.  Navigate to `backend/`
2.  Install dependencies:
    ```bash
    pip install -r requirements.txt
    ```
3.  Run the server:
    ```bash
    uvicorn app.main:app --reload
    ```
    API will be available at `http://localhost:8000`.
    Interactive docs at `http://localhost:8000/docs`.

### Mobile (Flutter)
1.  Navigate to `mobile/`
2.  Get dependencies:
    ```bash
    flutter pub get
    ```
3.  Run the app:
    ```bash
    flutter run
    ```

## Current Features (MVP)
- **Journaling**: Create daily entries with Good/Bad/Proposed Change critiques.
- **Streak System**: Enforces "4 entries/week" with "max 3 consecutive grace days".
- **Offline First**: Entries are saved locally (Isar DB) and synced to backend.
- **Location**: Browse design-relevant spots (Mock data for Seoul).

## Testing
- **Backend**: `pytest`
- **Mobile**: `flutter test`
- **Deployment**: see `docs/deployment.md`

## Pilot Execution Context
- Active pilot branch: `feature/real-user-pilot`
- Active worktree path: `.worktrees/real-user-pilot/`
- Multi-phase execution style used: implement -> verify -> fix loop -> phase snapshot -> task-exit cleanup.

### Mandatory Task Exit Checklist
1. Run verification commands for the task.
2. Capture phase snapshot: `scripts/capture_phase_snapshot.sh <phase-number>`.
3. Run cleanup: `scripts/task_exit_cleanup.sh`.
4. Confirm no stale background terminals/processes are left.

### Verified Commands Used
- Backend targeted tests:
  - `cd backend && JWT_SECRET_KEY=test-secret-key PYTHONPATH=.. pytest tests/api/test_export.py -v`
- Mobile targeted tests:
  - `cd mobile && flutter test test/features/reminder/reminder_service_test.dart`
  - `cd mobile && flutter test test/features/journal/data/export_repository_test.dart`
  - `cd mobile && flutter test test/features/journal/presentation/streak_status_card_test.dart`
- Phase E2E runner:
  - `scripts/run-e2e.sh`

### Database Preparation (Local)
- If you hit `sqlite3.OperationalError: no such table: users`, initialize schema once:
  - `cd backend`
  - `PYTHONPATH=.. python -c "from backend.app.db.session import Base, engine; import backend.app.models.domain; Base.metadata.create_all(bind=engine)"`

### API Entry Points
- Root welcome: `GET /` -> `{"message":"Welcome to the Design Note API"}`
- Primary interactive API docs: `GET /docs`

### Known Environment Caveats
- Remote push caveat:
  - Direct `git push` to `/mnt/e/git-origin/design-note.git` may fail with `remote unpack failed: unable to create temporary object directory`.
  - Workaround: update the bare repo branch via `git --git-dir=/mnt/e/git-origin/design-note.git fetch ...` and then sync local tracking with `git fetch origin`.
- Flutter web caveat during E2E:
  - Current build can fail from Isar-generated JS-unsafe integer literals in `mobile/lib/features/journal/data/local/journal_entry_schema.g.dart`.
  - Phase 4 E2E currently validates backend/API journey and browser smoke (docs route) rather than full Flutter-web UI journey.

### Artifact Paths
- Phase snapshots: `output/playwright/phase-<N>/`
- Phase 4 additional smoke artifact: `output/playwright/phase-4/e2e-backend-docs-smoke.png`

## Docker Deployment (Backend + Postgres + Nginx)
Files added:
- `backend/Dockerfile`
- `backend/docker-entrypoint.sh`
- `docker-compose.yml`
- `nginx/default.conf`

Run stack:
```bash
docker compose up --build -d
```

Endpoints:
- `http://localhost:8080/health`
- `http://localhost:8080/docs`

JWT secret handling:
- If `JWT_SECRET_KEY` is not provided, `backend/docker-entrypoint.sh` generates one at startup.
- For stable auth tokens across restarts, set `JWT_SECRET_KEY` explicitly in your environment or `.env`.

Optional `.env` example:
```dotenv
POSTGRES_DB=design_note
POSTGRES_USER=design_note
POSTGRES_PASSWORD=change_me
JWT_SECRET_KEY=replace_with_long_random_secret
NGINX_PORT=8080
```
