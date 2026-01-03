### Recommended stack (Flutter-first)

* Mobile: **Flutter**

  * State management: Riverpod (recommended) or Bloc
  * Local DB: Drift (SQLite) or Isar (fast object store)
  * Networking: Dio
  * Background tasks: WorkManager (Android) + BGTaskScheduler (iOS) via plugins
  * Push notifications: Firebase Cloud Messaging (FCM) + APNs
  * Maps: Google Maps Flutter plugin (or Mapbox if you need better styling/offline maps)

* Backend: **FastAPI (Python)**
  * FastAPI is a great fit if you want rapid iteration and strong typing via Pydantic.
* DB: **PostgreSQL** (journals, tags, users)
* Object storage: **S3-compatible** (AWS S3 / GCP / MinIO)
* Auth: OAuth + JWT; Apple/Google sign-in
* Search: PostgreSQL full-text initially; optional OpenSearch later
* Places data: Google Places / Apple Maps / OSM-based provider
* Scheduler/Workers:

  * Daily reminder jobs per user timezone
  * Notification fanout and retry

### Why Flutter fits this app

* Photo-first, form-heavy flows with lots of micro-interactions
* Custom UI (design-student aesthetic) without platform drift
* Reliable offline-first behavior in a single codebase

### Key architectural decisions

* **Offline-first mobile**: local DB stores drafts + completed entries; sync service uploads later.
* **Media pipeline**: compress on-device, generate thumbnails, upload originals via pre-signed URLs.
* **Event-driven reminders**: server computes who needs a reminder; device handles local delivery where possible.
* **Privacy-by-design**: location is optional; default to coarse storage; one-tap remove location from an entry.

### High-level components

* Flutter mobile app

  * Journal composer (required fields + validation)
  * Media capture/import
  * Lite annotation module (MVP): pin markers + basic boxes/circles
  * Offline cache + sync engine
  * Geofence manager (V1+)
* Backend API

  * Auth + user profile
  * Journal CRUD
  * Upload orchestration (pre-signed URLs)
  * Place suggestion API
  * Streak & enforcement logic
  * Notification scheduler
* Storage

  * Images in object storage (originals + thumbnails)
  * Metadata in Postgres

### Data model (minimum)

* `users`

  * id, email, name, timezone, preferred_journal_time, notification_settings, privacy_settings
* `journal_entries`

  * id, user_id, entry_date (local date), created_at, updated_at, status,
    location_lat/lng (nullable), location_accuracy (nullable), place_id (nullable)
* `journal_images`

  * id, entry_id, storage_key, thumb_key, width, height, hash,
    annotations (optional), exif_redacted (bool)
* `journal_fields`

  * entry_id, good_text, bad_text, proposed_change_text, ratings_json
* `tags`

  * id, type, label
* `entry_tags`

  * entry_id, tag_id
* `visits` (optional)

  * user_id, place_id, arrived_at

### Streak/enforcement logic

* Define a “day” by user timezone.
* Each day requires at least 1 `journal_entry` with status `submitted`.
* If user is offline:

  * allow local completion
  * sync later
  * server accepts with `entry_date` and device timestamp, within anti-cheat rules.

### Anti-cheat (lightweight)

* Prevent backfilling months at once:

  * allow make-up within configurable window (e.g., 36 hours)
  * store device + server timestamps
* Soft enforcement: don’t over-police; focus on habit.