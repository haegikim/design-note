### Mobile (MVP)
- App shell + navigation
- Onboarding + permissions
- Journal composer:
  - camera capture
  - gallery import
  - multi-image support
  - form validation + required fields
- Local storage:
  - SQLite schema
  - draft autosave
  - sync queue
- Streak UI:
  - calendar view
  - today status
- Notifications:
  - local scheduled reminders

### Backend (MVP)
- Auth endpoints + user profile
- Journal CRUD endpoints
- Upload flow:
  - pre-signed URL for object storage
  - finalize upload
- Streak computation endpoint
- Place suggestions endpoint (proxy to Places API)
- Scheduler worker:
  - daily reminders per timezone

### DevOps
- CI for mobile + backend
- Staging + production environments
- Object storage lifecycle rules
- Observability:
  - API logs
  - crash reporting

### QA
- Permission matrix testing
- Offline/online transitions
- Timezone boundary tests
- Notification reliability tests
