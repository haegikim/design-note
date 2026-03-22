---
task_complexity: complex
---

# Implementation Plan: Ready-to-Deploy MVP Finalization

## Plan Overview
This plan outlines the finalization and deployment preparation for the "design-note" MVP. It utilizes a monolithic deployment strategy with Tailscale Funnel.
- **Total Phases**: 5
- **Agents Involved**: `devops_engineer`, `security_engineer`, `coder`, `code_reviewer`
- **Execution Profile**: Predominantly sequential due to direct dependencies, with a final read-only review phase.

## Dependency Graph
```
Phase 1 (Infra: MinIO & Docker) -> Phase 2 (Security: Auth Hardening)
Phase 2 -> Phase 3 (Backend: Core Features)
Phase 3 -> Phase 4 (Mobile: Sync & UI)
Phase 4 -> Phase 5 (Quality: Review)
```

## Phase 1: Infrastructure & Storage Foundation
**Objective**: Setup MinIO, Nginx proxy, and Docker Compose stack for monolithic deployment.
- **Agent**: `devops_engineer`
- **Files to Modify**:
  - `docker-compose.yml`: Add MinIO service and Nginx service.
  - `nginx/default.conf`: Configure routing for `/api/` to FastAPI and `/storage/` to MinIO.
  - `.env.example`: Add MinIO root user/password placeholders.
- **Validation**: Run `docker-compose up -d` and verify Nginx responds on port 80/443 and MinIO console is accessible via Tailscale network.
- **Dependencies**: `blocked_by`: [], `blocks`: [2, 3]

## Phase 2: Security & Authentication Hardening
**Objective**: Replace custom plain-text password handling with `passlib` bcrypt hashing and secure JWTs.
- **Agent**: `security_engineer`
- **Files to Modify**:
  - `backend/requirements.txt`: Add `passlib[bcrypt]`.
  - `backend/app/api/auth.py`: Update signup/signin routes to use hashing.
  - `backend/app/core/security.py` (Create if missing): Extract token generation and password verification logic here.
- **Validation**: Run backend tests `pytest backend/tests/api/test_auth.py` and ensure they pass. Verify login succeeds only with hashed passwords.
- **Dependencies**: `blocked_by`: [1], `blocks`: [3]

## Phase 3: Backend Core Features (Streaks, S3, Export)
**Objective**: Implement gamification streaks, pre-signed S3 URL generation for MinIO, and Markdown/PDF export logic.
- **Agent**: `coder`
- **Files to Modify/Create**:
  - `backend/requirements.txt`: Add `boto3` (for S3 API) and `markdown2`/`pdfkit` (for exports).
  - `backend/app/services/storage.py`: Implement `boto3` client connecting to local MinIO container.
  - `backend/app/api/journal.py`: Update payload to accept S3 URLs. Add `/export` endpoint.
  - `backend/app/api/streaks.py` (Create): Implement streak calculation logic based on journal timestamps.
- **Validation**: Write and run unit tests for streak calculation and S3 mock uploads.
- **Dependencies**: `blocked_by`: [2], `blocks`: [4]

## Phase 4: Mobile App Finalization (Sync, Geofencing)
**Objective**: Update the Flutter app to use new auth endpoints, upload images directly to MinIO, and integrate mock geofencing.
- **Agent**: `coder`
- **Files to Modify**:
  - `mobile/lib/features/journal/data/sync_service.dart`: Update to request pre-signed URLs, upload to MinIO, and then sync JSON.
  - `mobile/lib/features/explore/data/places_repository.dart`: Finalize mock location fetch.
  - `mobile/lib/features/auth/`: Update to handle any changed JWT payload structure.
- **Validation**: Run Flutter tests (`flutter test`). Manually run the app in the simulator to verify offline entry creation and subsequent sync.
- **Dependencies**: `blocked_by`: [3], `blocks`: [5]

## Phase 5: Code Review & Quality Assurance
**Objective**: Comprehensive review of all changes to ensure no regressions and secure configurations.
- **Agent**: `code_reviewer`
- **Files**: All modified files from Phases 1-4.
- **Validation**: Generate a review report. If major issues are found, they must be remediated before closing the session.
- **Dependencies**: `blocked_by`: [4], `blocks`: []

## Token/Cost Estimate
| Phase | Agent | Est. Input Tokens | Est. Output Tokens |
|-------|-------|-------------------|--------------------|
| 1 | devops_engineer | 1500 | 500 |
| 2 | security_engineer | 2000 | 800 |
| 3 | coder | 3000 | 1500 |
| 4 | coder | 3500 | 1500 |
| 5 | code_reviewer | 5000 | 500 |
