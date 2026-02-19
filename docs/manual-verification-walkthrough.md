# Manual Verification Walkthrough (Progress So Far)

This walkthrough verifies completed progress on branch `feature/real-user-pilot`.

## 1) Confirm branch and clean state

```bash
cd /home/hgkim/kode/design-note/.worktrees/real-user-pilot
git branch --show-current
git status --short --branch
```

Expected:
- Branch is `feature/real-user-pilot`
- No pending changes

## 2) Confirm completed task commits

```bash
git log --oneline -n 15
```

You should see these key commits:
- `3d17adb` / `1cfcaff` / `dd3ab76` (auth)
- `210b81f` / `03a2c13` (journal auth + image metadata + idempotency scope fix)
- `110e589` / `f5d849d` / `a676843` (uploads + authz hardening)
- `83bb152` (sync retry + idempotency header)
- `3fa195a` (reminder settings + scheduling)
- `1a88215` (phase snapshot automation)
- `609eabf` (task-exit cleanup script)
- `71ff642` (global collaboration rules in AGENTS)

## 3) Backend verification

### 3.0) Prepare database server/runtime

For automated tests in this repo, no external DB server is required (tests use in-memory SQLite via fixtures).

For manual API smoke checks, prepare a local DB file and app env:

```bash
cd /home/hgkim/kode/design-note/.worktrees/real-user-pilot/backend
export JWT_SECRET_KEY=test-secret-key
export DATABASE_URL=sqlite:///./design_note_pilot.db
```

Optional reset for clean manual verification:

```bash
rm -f design_note_pilot.db
```

Then start backend from this same shell so env vars apply.

Initialize schema (required before manual API smoke checks):

```bash
PYTHONPATH=.. python -c "from backend.app.db.session import Base, engine; import backend.app.models.domain; Base.metadata.create_all(bind=engine)"
```

Expected:
- `design_note_pilot.db` is created (for SQLite URL)
- Tables including `users`, `journal_entries`, and `journal_images` exist

### 3.1) Run backend tests

```bash
cd backend
JWT_SECRET_KEY=test-secret-key PYTHONPATH=.. pytest -q tests/api/test_auth.py
JWT_SECRET_KEY=test-secret-key PYTHONPATH=.. pytest -q tests/api/test_journal.py
JWT_SECRET_KEY=test-secret-key PYTHONPATH=.. pytest -q tests/api/test_uploads.py
```

Expected:
- All tests pass.

## 4) Mobile verification

```bash
cd ../mobile
flutter test test/features/auth/presentation/sign_in_screen_test.dart
flutter test test/features/journal/data/sync_service_test.dart
flutter test test/features/reminder/reminder_service_test.dart
```

Expected:
- All tests pass.

## 5) Manual API smoke checks (optional but recommended)

From repo root:

```bash
cd /home/hgkim/kode/design-note/.worktrees/real-user-pilot/backend
export JWT_SECRET_KEY=test-secret-key
export DATABASE_URL=sqlite:///./design_note_pilot.db
PYTHONPATH=.. python -c "from backend.app.db.session import Base, engine; import backend.app.models.domain; Base.metadata.create_all(bind=engine)"
PYTHONPATH=.. uvicorn backend.app.main:app --host 127.0.0.1 --port 8000
```

In another terminal:

```bash
# Signup
curl -s -X POST http://127.0.0.1:8000/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"pilot@example.com","password":"secret123","full_name":"Pilot"}'

# Signin
curl -s -X POST http://127.0.0.1:8000/auth/signin \
  -H "Content-Type: application/json" \
  -d '{"email":"pilot@example.com","password":"secret123"}'
```

Then test journal + upload flow with bearer token:

```bash
# 1) Get token from signin response (requires jq)
TOKEN=$(curl -s -X POST http://127.0.0.1:8000/auth/signin \
  -H "Content-Type: application/json" \
  -d '{"email":"pilot@example.com","password":"secret123"}' | jq -r '.access_token')

echo "$TOKEN"

# 2) Create journal entry
curl -s -X POST http://127.0.0.1:8000/journals/ \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "entry_date":"2026-02-18T10:00:00",
    "good_text":"Observed strong layout rhythm",
    "bad_text":"Wayfinding signage is unclear",
    "proposed_change_text":"Increase contrast and size for signs",
    "client_entry_id":"manual-verify-001",
    "images":[
      {"storage_key":"uploads/u_1/sample.jpg","width":1080,"height":720}
    ]
  }'

# 3) Request upload presign URL
PRESIGN=$(curl -s -X POST http://127.0.0.1:8000/uploads/presign \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"filename":"sample.jpg","content_type":"image/jpeg"}')

echo "$PRESIGN"
STORAGE_KEY=$(echo "$PRESIGN" | jq -r '.storage_key')
echo "$STORAGE_KEY"

# 4) Finalize upload using returned storage_key
curl -s -X POST http://127.0.0.1:8000/uploads/finalize \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"storage_key\":\"$STORAGE_KEY\"}"
```

Expected:
- `/journals/` returns `200` with `user_id` and entry payload.
- `/uploads/presign` returns `200` with `storage_key` and `upload_url`.
- `/uploads/finalize` returns `200` with `storage_key` and `file_url`.

## 6) Verify phase-exit snapshot artifacts

```bash
cd /home/hgkim/kode/design-note/.worktrees/real-user-pilot
find output/playwright/phase-1 -maxdepth 1 -type f | sort
```

Expected files:
- `output/playwright/phase-1/desktop.png`
- `output/playwright/phase-1/mobile.png`
- `output/playwright/phase-1/snapshot.md`

To regenerate:

```bash
./scripts/capture_phase_snapshot.sh 1
```

## 7) Verify task-exit cleanup script

```bash
./scripts/task_exit_cleanup.sh
```

Expected:
- Prints `Task-exit cleanup complete.`

## 8) Current completed scope summary

Completed:
- Auth endpoints + JWT validation hardening
- Journal create auth enforcement + image metadata persistence
- Per-user idempotency safety in journals
- Upload presign/finalize endpoints + cross-user finalize protection
- Offline sync retry behavior + `Idempotency-Key` header
- Daily reminder settings/service integration
- Phase-exit snapshot automation and Phase 1 artifacts
- Task-exit process cleanup automation

Not yet completed in plan:
- Remaining Phase 3 tasks (CSV export, streak status card)
- Phase 4 E2E suite + final readiness report
