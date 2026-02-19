# Real-User Pilot ASAP Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Ship a real-user pilot where users can sign up/sign in, create a required journal entry with 1+ image, sync reliably offline/online, receive reminders, and export entries.

**Architecture:** Keep the current FastAPI + Flutter structure and complete one vertical slice end-to-end. Use minimal auth (JWT), object storage-compatible upload flow, resilient sync queue with idempotency, and Flutter Web E2E on top of unit/integration tests. Execute phase-by-phase with strict verification-fix cycles before advancing.

**Tech Stack:** FastAPI, SQLAlchemy, Pydantic, Flutter, Riverpod, Isar, Dio, pytest, flutter test, Playwright.

---

## Definition of Done (Global)
- Pilot user can create account, sign in, and persist session.
- User can create one journal entry/day with required text fields and 1+ image.
- Offline-created entry syncs automatically when network is restored without duplicates.
- Streak status is visible and matches backend rules.
- Reminder is scheduled and fires at selected local time.
- Entry list export works in CSV.
- CI/local verification passes:
  - `cd backend && pytest`
  - `cd mobile && flutter test`
  - `npx playwright test` (Flutter web E2E)
- Verification-fix loop completed for every failing test until all pass.

## Execution Rules (Mandatory)
- Use `@test-driven-development` for each feature slice.
- Use `@systematic-debugging` for every failure before changing code.
- Use `@verification-before-completion` at end of each phase.
- Use commit cadence: one commit per completed task.
- Do not advance phase until phase “Done Criteria” is met.

## Phase Exit Snapshot Protocol (Mandatory)
- At the end of every phase, capture frontend evidence snapshots and store under:
  - `output/playwright/phase-<N>/`
- Required artifacts per phase:
  - `snapshot.md` (DOM/accessibility snapshot)
  - `desktop.png` (1440x900)
  - `mobile.png` (390x844)
- Snapshot run must happen after verification passes for that phase.
- If snapshot capture fails, fix environment/tooling first; phase is not complete.

## Phase 1: Auth + Minimal Journal Submit (Vertical Slice Core)

### Task 1: Backend auth endpoints (signup/signin/me)
**Files:**
- Create: `backend/app/api/auth.py`
- Create: `backend/app/schemas/auth.py`
- Modify: `backend/app/models/domain.py`
- Modify: `backend/app/main.py`
- Test: `backend/tests/api/test_auth.py`

**Step 1: Write failing tests**
```python
def test_signup_returns_token(client): ...
def test_signin_returns_token(client): ...
def test_me_requires_token(client): ...
```

**Step 2: Run tests (expect FAIL)**
Run: `cd backend && pytest backend/tests/api/test_auth.py -v`

**Step 3: Implement minimal auth**
```python
@router.post("/auth/signup")
def signup(payload: SignUpRequest, db: Session = Depends(get_db)): ...

@router.post("/auth/signin")
def signin(payload: SignInRequest, db: Session = Depends(get_db)): ...

@router.get("/auth/me")
def me(user: User = Depends(get_current_user)): ...
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd backend && pytest backend/tests/api/test_auth.py -v`

**Step 5: Commit**
```bash
git add backend/app/api/auth.py backend/app/schemas/auth.py backend/app/models/domain.py backend/app/main.py backend/tests/api/test_auth.py
git commit -m "feat: add minimal JWT auth endpoints for pilot"
```

### Task 2: Journal requires authenticated user + image metadata
**Files:**
- Modify: `backend/app/api/journal.py`
- Modify: `backend/app/schemas/journal.py`
- Modify: `backend/app/models/domain.py`
- Test: `backend/tests/api/test_journal.py`

**Step 1: Write failing tests**
```python
def test_create_journal_requires_auth(client): ...
def test_create_journal_with_image_metadata(client, auth_header): ...
```

**Step 2: Run tests (expect FAIL)**
Run: `cd backend && pytest backend/tests/api/test_journal.py -v`

**Step 3: Implement minimal change**
```python
def create_journal_entry(entry: JournalEntryCreate, user: User = Depends(get_current_user), db: Session = Depends(get_db)): ...
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd backend && pytest backend/tests/api/test_journal.py -v`

**Step 5: Commit**
```bash
git add backend/app/api/journal.py backend/app/schemas/journal.py backend/app/models/domain.py backend/tests/api/test_journal.py
git commit -m "feat: enforce auth and image metadata in journal creation"
```

### Task 3: Mobile auth screens + token wiring
**Files:**
- Create: `mobile/lib/features/auth/presentation/sign_in_screen.dart`
- Create: `mobile/lib/features/auth/presentation/sign_up_screen.dart`
- Create: `mobile/lib/features/auth/data/auth_repository.dart`
- Modify: `mobile/lib/core/providers.dart`
- Modify: `mobile/lib/main.dart`
- Test: `mobile/test/features/auth/presentation/sign_in_screen_test.dart`

**Step 1: Write failing widget/unit tests**
```dart
testWidgets('sign in submits credentials and stores token', ...);
```

**Step 2: Run tests (expect FAIL)**
Run: `cd mobile && flutter test mobile/test/features/auth/presentation/sign_in_screen_test.dart`

**Step 3: Implement minimal auth UI/state**
```dart
final authTokenProvider = StateProvider<String?>((ref) => null);
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd mobile && flutter test mobile/test/features/auth/presentation/sign_in_screen_test.dart`

**Step 5: Commit**
```bash
git add mobile/lib/features/auth mobile/lib/core/providers.dart mobile/lib/main.dart mobile/test/features/auth/presentation/sign_in_screen_test.dart
git commit -m "feat: add pilot auth flow and token state"
```

### Phase 1 Done Criteria
- User can sign up/sign in from mobile.
- Auth token is used for journal submission.
- Backend tests + mobile auth tests pass.

---

## Phase 2: Image Upload + Reliable Sync Queue

### Task 4: Upload handshake API (presign/finalize) + storage abstraction
**Files:**
- Create: `backend/app/api/uploads.py`
- Create: `backend/app/services/storage.py`
- Modify: `backend/app/main.py`
- Test: `backend/tests/api/test_uploads.py`

**Step 1: Write failing tests**
```python
def test_create_upload_url(client, auth_header): ...
def test_finalize_upload(client, auth_header): ...
```

**Step 2: Run tests (expect FAIL)**
Run: `cd backend && pytest backend/tests/api/test_uploads.py -v`

**Step 3: Implement minimal endpoints**
```python
@router.post("/uploads/presign")
def presign(...): ...
@router.post("/uploads/finalize")
def finalize(...): ...
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd backend && pytest backend/tests/api/test_uploads.py -v`

**Step 5: Commit**
```bash
git add backend/app/api/uploads.py backend/app/services/storage.py backend/app/main.py backend/tests/api/test_uploads.py
git commit -m "feat: add upload presign/finalize flow for journal images"
```

### Task 5: Mobile sync queue retry/idempotency hardening
**Files:**
- Modify: `mobile/lib/features/journal/data/sync_service.dart`
- Modify: `mobile/lib/features/journal/data/journal_repository.dart`
- Modify: `mobile/lib/features/journal/data/local/journal_entry_schema.dart`
- Test: `mobile/test/features/journal/data/sync_service_test.dart`

**Step 1: Write failing tests**
```dart
test('failed sync remains pending and retries later', ...);
test('successful retry marks synced once', ...);
```

**Step 2: Run tests (expect FAIL)**
Run: `cd mobile && flutter test mobile/test/features/journal/data/sync_service_test.dart`

**Step 3: Implement minimal retry/backoff + idempotency key**
```dart
await dio.post('/journals/', data: payload, options: Options(headers: {'Idempotency-Key': entry.clientEntryId}));
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd mobile && flutter test mobile/test/features/journal/data/sync_service_test.dart`

**Step 5: Commit**
```bash
git add mobile/lib/features/journal/data/sync_service.dart mobile/lib/features/journal/data/journal_repository.dart mobile/lib/features/journal/data/local/journal_entry_schema.dart mobile/test/features/journal/data/sync_service_test.dart
git commit -m "feat: harden offline sync queue retry and idempotency"
```

### Phase 2 Done Criteria
- Image upload flow works in app and backend.
- Offline entry sync recovers after reconnect without duplicates.
- Upload/sync tests pass.

---

## Phase 3: Reminders + Export + Streak Visibility

### Task 6: Daily reminder configuration in mobile
**Files:**
- Create: `mobile/lib/features/reminder/reminder_service.dart`
- Create: `mobile/lib/features/reminder/reminder_settings_screen.dart`
- Modify: `mobile/lib/main.dart`
- Test: `mobile/test/features/reminder/reminder_service_test.dart`

**Step 1: Write failing tests**
```dart
test('schedules daily reminder at selected local time', ...);
```

**Step 2: Run tests (expect FAIL)**
Run: `cd mobile && flutter test mobile/test/features/reminder/reminder_service_test.dart`

**Step 3: Implement minimal reminder scheduling**
```dart
Future<void> scheduleDaily(TimeOfDay time) async { ... }
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd mobile && flutter test mobile/test/features/reminder/reminder_service_test.dart`

**Step 5: Commit**
```bash
git add mobile/lib/features/reminder mobile/lib/main.dart mobile/test/features/reminder/reminder_service_test.dart
git commit -m "feat: add daily reminder settings and scheduling"
```

### Task 7: CSV export endpoint + mobile trigger
**Files:**
- Create: `backend/app/api/export.py`
- Modify: `backend/app/main.py`
- Create: `mobile/lib/features/journal/data/export_repository.dart`
- Test: `backend/tests/api/test_export.py`
- Test: `mobile/test/features/journal/data/export_repository_test.dart`

**Step 1: Write failing tests**
```python
def test_export_csv_contains_user_entries(client, auth_header): ...
```

**Step 2: Run tests (expect FAIL)**
Run: `cd backend && pytest backend/tests/api/test_export.py -v`
Run: `cd mobile && flutter test mobile/test/features/journal/data/export_repository_test.dart`

**Step 3: Implement minimal export**
```python
@router.get("/export/csv")
def export_csv(user: User = Depends(get_current_user)): ...
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd backend && pytest backend/tests/api/test_export.py -v`
Run: `cd mobile && flutter test mobile/test/features/journal/data/export_repository_test.dart`

**Step 5: Commit**
```bash
git add backend/app/api/export.py backend/app/main.py backend/tests/api/test_export.py mobile/lib/features/journal/data/export_repository.dart mobile/test/features/journal/data/export_repository_test.dart
git commit -m "feat: add csv export for pilot users"
```

### Task 8: Streak status card in journal home
**Files:**
- Modify: `mobile/lib/features/journal/presentation/journal_form_screen.dart`
- Create: `mobile/lib/features/journal/presentation/widgets/streak_status_card.dart`
- Test: `mobile/test/features/journal/presentation/streak_status_card_test.dart`

**Step 1: Write failing tests**
```dart
testWidgets('shows weekly count and compliance status', ...);
```

**Step 2: Run tests (expect FAIL)**
Run: `cd mobile && flutter test mobile/test/features/journal/presentation/streak_status_card_test.dart`

**Step 3: Implement minimal UI/state**
```dart
if (!streak.isCompliant) Text('Needs attention');
```

**Step 4: Re-run tests (expect PASS)**
Run: `cd mobile && flutter test mobile/test/features/journal/presentation/streak_status_card_test.dart`

**Step 5: Commit**
```bash
git add mobile/lib/features/journal/presentation/journal_form_screen.dart mobile/lib/features/journal/presentation/widgets/streak_status_card.dart mobile/test/features/journal/presentation/streak_status_card_test.dart
git commit -m "feat: add streak visibility card to journal screen"
```

### Phase 3 Done Criteria
- User can set reminder time and schedule reminder.
- User can export their entries as CSV.
- User sees current streak compliance state.
- Reminder/export/streak tests pass.

---

## Phase 4: E2E (Playwright) + Verification-Fix Cycles + Pilot Exit

### Task 9: Playwright harness for Flutter web pilot journey
**Files:**
- Create: `playwright.config.ts`
- Create: `e2e/pilot-auth-journal.spec.ts`
- Create: `e2e/pilot-offline-sync.spec.ts`
- Create: `e2e/pilot-export.spec.ts`
- Create: `scripts/run-e2e.sh`

**Step 1: Write failing E2E specs**
```ts
test('signup -> create journal with image -> see streak', async ({ page }) => { ... });
test('offline create then online sync', async ({ page, context }) => { ... });
```

**Step 2: Run E2E (expect FAIL initially)**
Run: `npx playwright test --reporter=list`

**Step 3: Implement app/test hooks minimally**
```ts
await context.setOffline(true);
await context.setOffline(false);
```

**Step 4: Verification-fix cycle**
- For each failing spec:
  - Reproduce with one spec: `npx playwright test e2e/<file>.spec.ts -g "<test name>"`
  - Diagnose root cause using `@systematic-debugging`
  - Apply smallest fix
  - Re-run single spec, then full suite
- Repeat until all green.

**Step 5: Commit**
```bash
git add playwright.config.ts e2e scripts/run-e2e.sh
git commit -m "test: add playwright e2e for pilot critical flows"
```

### Task 10: Full verification gate and pilot readiness report
**Files:**
- Create: `docs/plans/2026-02-18-real-user-pilot-readiness-report.md`

**Step 1: Run full verification**
Run:
```bash
cd backend && pytest
cd mobile && flutter test
npx playwright test
```

**Step 2: Verification-fix cycle (mandatory)**
- If any check fails, fix and rerun failed scope first, then full suite again.
- No open known critical issues allowed.

**Step 3: Produce readiness report**
Include:
- Passed/failed matrix
- Remaining known issues (if any)
- Rollout constraints
- Pilot go/no-go decision

**Step 4: Commit**
```bash
git add docs/plans/2026-02-18-real-user-pilot-readiness-report.md
git commit -m "docs: add pilot readiness verification report"
```

### Phase 4 Done Criteria
- Playwright E2E passes for auth, submit, offline/online sync, export.
- Backend and mobile tests pass.
- Readiness report created with explicit go/no-go.

---

## Pilot Exit Criteria (Final Done)
- All Phase 1-4 done criteria met.
- No Sev-1/Sev-2 defects in critical journey:
  - sign up/sign in
  - create entry with image
  - sync after offline
  - reminder schedule
  - CSV export
- Observed successful end-to-end run on local/staging environment at least 3 consecutive times.

## Suggested Command Checklist (Per Phase)
```bash
cd backend && pytest
cd mobile && flutter test
npx playwright test --reporter=list
```
