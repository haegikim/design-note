## FILE: `docs/03_architecture_plan.md`

### Recommended stack (Flutter-first)

#### Flutter mobile app
- **Language/SDK**: Flutter (Dart)
- **State management (pick 1)**
  - Riverpod (recommended)
  - Bloc
- **Networking**
  - Dio
  - Retrofit (codegen on top of Dio) (optional)
- **Offline DB / local persistence (pick 1)**
  - Drift (SQLite) — strong for relational journaling + queries
  - Isar — fast object store, great for offline-first UX
  - Hive — simplest key-value (good for settings/cache; not ideal as primary journal DB)
- **Auth (client)**
  - firebase_auth (if using Firebase auth)
  - or AppAuth (OIDC) + your backend token exchange
  - sign_in_with_apple (Apple)
  - google_sign_in (Google)
- **Camera / gallery / media permissions (shortlist)**
  - camera (direct camera control)
  - image_picker (simple capture + gallery pick)
  - photo_manager (advanced gallery access, albums, pagination)
  - permission_handler (permissions abstraction)
- **Image compression / thumbnails / EXIF handling**
  - flutter_image_compress (compression + resize)
  - image (pure Dart image ops; thumbnails, basic transforms)
  - exif (read EXIF) + your own redaction logic (optional)
- **Lite annotation (MVP) — pins + simple shapes (shortlist)**
  - Custom implementation: CustomPainter + GestureDetector/InteractiveViewer (recommended for lite scope)
  - flutter_painter (if you want to accelerate shapes/overlays)
  - perfect_freehand (only if you later add freehand; deferred)
- **Maps & place browsing**
  - flutter_naver_map (best for Korea-specific detail)
  - geolocator (location)
  - geocoding (reverse geocode)
  - (Places search recommended via backend proxy using Naver/Kakao Search APIs)
- **Geofencing / background location reminders (V1+)**
  - geofence_service (geofence events + callbacks)
  - geolocator (baseline location + permissions)
  - background_fetch (light periodic fetch; iOS constraints apply)
  - workmanager (Android reliable background tasks)
  - Note: iOS geofencing limits and background execution policies apply regardless of plugin.
- **Notifications**
  - firebase_messaging (push)
  - flutter_local_notifications (local scheduled notifications)
- **Background upload / retry**
  - workmanager (Android)
  - background_fetch (iOS best-effort periodic)
  - dio + retry interceptor (network retry)
- **Analytics / crash**
  - firebase_crashlytics
  - firebase_analytics (optional)

#### Backend
- Backend: **FastAPI (Python)** or **NestJS (Node.js)**
  - FastAPI is a great fit if you want rapid iteration and strong typing via Pydantic.
- DB: **PostgreSQL**
- Object storage: **S3-compatible** (AWS S3 / GCP / MinIO)
- Upload: pre-signed URLs
- Search: Postgres full-text initially; optional OpenSearch later
- Scheduler/Workers:
  - daily reminder jobs per user timezone
  - notification fanout and retry

### Why Flutter fits this app
- Photo-first, form-heavy flows with lots of micro-interactions
- Custom UI (design-student aesthetic) without platform drift
- Reliable offline-first behavior in a single codebase

### Key architectural decisions
- **Offline-first mobile**: local DB stores drafts + completed entries; sync service uploads later.
- **Media pipeline**: compress on-device, generate thumbnails, upload originals via pre-signed URLs.
- **Event-driven reminders**: server computes who needs a reminder; device handles local delivery where possible.
- **Privacy-by-design**: location is optional; default to coarse storage; one-tap remove location from an entry.

### High-level components
- Flutter mobile app
  - Journal composer (required fields + validation)
  - Media capture/import
  - Lite annotation module (MVP): pin markers + basic boxes/circles
  - Offline cache + sync engine
  - Geofence manager (V1+)
- Backend API
  - Auth + user profile
  - Journal CRUD
  - Upload orchestration (pre-signed URLs)
  - Place suggestion API
  - Streak & enforcement logic
  - Notification scheduler
- Storage
  - Images in object storage (originals + thumbnails)
  - Metadata in Postgres

### Data model (minimum)
- `users`
  - id, email, name, timezone, preferred_journal_time, notification_settings, privacy_settings
- `journal_entries`
  - id, user_id, entry_date (local date), created_at, updated_at, status,
    location_lat/lng (nullable), location_accuracy (nullable), place_id (nullable)
- `journal_images`
  - id, entry_id, storage_key, thumb_key, width, height, hash,
    annotations (optional), exif_redacted (bool)
- `journal_fields`
  - entry_id, good_text, bad_text, proposed_change_text, ratings_json
- `tags`
  - id, type, label
- `entry_tags`
  - entry_id, tag_id
- `visits` (optional)
  - user_id, place_id, arrived_at

### Streak/enforcement logic
- Define a “day” by user timezone.
- Each day requires at least 1 `journal_entry` with status `submitted`.
- If user is offline:
  - allow local completion
  - sync later
  - server accepts with `entry_date` and device timestamp, within anti-cheat rules.

### Anti-cheat (lightweight)
- Prevent backfilling months at once:
  - allow make-up within configurable window (e.g., 36 hours)
  - store device + server timestamps
- Soft enforcement: don’t over-police; focus on habit.
