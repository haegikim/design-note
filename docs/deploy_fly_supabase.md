# Cloud Deployment Guide: Supabase + Fly.io

This document provides complete, production-ready instructions for deploying the **Design Note** FastAPI backend to **Fly.io** (Seoul region `icn`) connected to **Supabase** (PostgreSQL database + S3-compatible object storage), and building the **Flutter Android** app against the cloud backend.

---

## Architecture Overview

```mermaid
%%{init: {'theme':'base','themeVariables':{'darkMode':true,'primaryColor':'#1f2a3a','primaryBorderColor':'#79c0ff','primaryTextColor':'#e6edf3','secondaryColor':'#30363d','tertiaryColor':'#21262d','lineColor':'#79c0ff','textColor':'#e6edf3','titleColor':'#e6edf3','clusterBkg':'#161b22','clusterBorder':'#3b82f6','edgeLabelBackground':'#161b22','actorBkg':'#1f2a3a','actorBorder':'#79c0ff','actorTextColor':'#e6edf3','actorLineColor':'#79c0ff','signalColor':'#79c0ff','signalTextColor':'#e6edf3','labelBoxBkgColor':'#1f2a3a','labelBoxBorderColor':'#79c0ff','labelTextColor':'#e6edf3','loopTextColor':'#e6edf3','noteBkgColor':'#30363d','noteTextColor':'#e6edf3','noteBorderColor':'#79c0ff','activationBkgColor':'#30363d','activationBorderColor':'#79c0ff','sequenceNumberColor':'#0d1117','classText':'#e6edf3'}}}%%
flowchart TD
    Client["📱 Android / iOS Flutter App"] -->|"HTTPS REST API"| Fly["🚀 Fly.io: FastAPI Backend<br/>Region: Seoul (icn)"]
    Fly -->|"SQLAlchemy Pooler: Port 6543"| SupaDB[("🗄️ Supabase PostgreSQL<br/>Region: ap-northeast-2")]
    Fly -->|"Presigned S3 Upload / Download"| SupaS3["🪣 Supabase Storage<br/>Bucket: journal-photos"]
    Fly -->|"Curated Drop & AI Remix"| Gemini["✨ Gemini 2.0 / Imagen API"]
```

---

## 1. Supabase Setup (PostgreSQL + Object Storage)

### 1.1 Create Supabase Project
1. Log in to the [Supabase Dashboard](https://supabase.com/dashboard).
2. Click **New Project** and select your organization.
3. Name the project: `design-note-prod`.
4. Generate and securely save a strong **Database Password**.
5. **Region**: Select **Northeast Asia (Seoul) `ap-northeast-2`** for lowest mobile latency.
6. Pricing Plan: Free Tier or Pro.

---

### 1.2 Get Database Connection Strings
1. Navigate to **Project Settings** -> **Database**.
2. Under **Connection string**, select **URI**:
   * **Transaction Pooler (Port 6543 - Recommended for FastAPI & high concurrency):**
     ```text
     postgresql://postgres.[YOUR-PROJECT-REF]:[YOUR-PASSWORD]@aws-0-ap-northeast-2.pooler.supabase.com:6543/postgres?sslmode=require
     ```
   * **Session Mode / Direct (Port 5432):**
     ```text
     postgresql://postgres:[YOUR-PASSWORD]@db.[YOUR-PROJECT-REF].supabase.co:5432/postgres?sslmode=require
     ```

---

### 1.3 Configure Storage Buckets for Journal Photos & Remixes
1. Go to **Storage** -> **New Bucket**.
2. Create bucket: `journal-photos`.
3. Toggle **Public bucket** to `ON` (or configure authenticated RLS read access).
4. Go to **Storage** -> **Settings** -> **S3 Connection**:
   * Note down the **S3 Endpoint URL** (e.g. `https://[YOUR-PROJECT-REF].supabase.co/storage/v1/s3`).
   * Generate an **S3 Access Key** and **Secret Key** under **Storage Settings** -> **Access Keys**.

---

## 2. Fly.io Backend Deployment

### 2.1 Install & Authenticate `flyctl`
If not already installed:
* **macOS / Linux:**
  ```bash
  curl -L https://fly.io/install.sh | sh
  ```
* **Windows (PowerShell):**
  ```powershell
  pwsh -Command "iwr https://fly.io/install.ps1 -useb | iex"
  ```

Authenticate:
```bash
fly auth login
```

---

### 2.2 Configure `fly.toml`
Verify that `fly.toml` exists in the repository root. Ensure the region is set to Seoul (`icn`):

```toml
app = "design-note-api"
primary_region = "icn"

[build]
  dockerfile = "Dockerfile"

[env]
  PORT = "8080"

[http_service]
  internal_port = 8080
  force_https = true
  auto_stop_machines = true
  auto_start_machines = true
  min_machines_running = 1
  processes = ["app"]

[[http_service.checks]]
  grace_period = "10s"
  interval = "30s"
  method = "GET"
  timeout = "5s"
  path = "/health"
```

---

### 2.3 Set Production Secrets
Set your Supabase credentials, JWT encryption key, and storage settings securely in Fly.io:

```bash
fly secrets set \
  DATABASE_URL="postgresql://postgres.[YOUR-PROJECT-REF]:[YOUR-PASSWORD]@aws-0-ap-northeast-2.pooler.supabase.com:6543/postgres?sslmode=require" \
  JWT_SECRET_KEY="$(python3 -c 'import secrets; print(secrets.token_urlsafe(48))')" \
  S3_ENDPOINT_URL="https://[YOUR-PROJECT-REF].supabase.co/storage/v1/s3" \
  S3_ACCESS_KEY_ID="[YOUR-SUPABASE-S3-ACCESS-KEY]" \
  S3_SECRET_ACCESS_KEY="[YOUR-SUPABASE-S3-SECRET-KEY]" \
  S3_BUCKET_NAME="journal-photos"
```

---

### 2.4 Deploy Backend
Deploy the container to Fly.io:

```bash
fly deploy
```

> **Note on Database Initialization:**
> `backend/docker-entrypoint.sh` runs `Base.metadata.create_all` during container startup, automatically creating tables (`users`, `journal_entries`, `journal_images`, `daily_outfits`) on your Supabase Postgres database.

---

## 3. Post-Deployment Verification

### 3.1 Health Check
```bash
curl -sS https://<YOUR-FLY-APP-NAME>.fly.dev/health
# Expected: {"status":"healthy"}
```

### 3.2 Interactive Swagger UI
Open in browser:
```text
https://<YOUR-FLY-APP-NAME>.fly.dev/docs
```

### 3.3 Auth & Fashion Drop Smoke Tests
```bash
# 1. Sign up test user
TOKEN=$(curl -sS -X POST "https://<YOUR-FLY-APP-NAME>.fly.dev/auth/signup" \
  -H "Content-Type: application/json" \
  -d '{"email":"designer@example.com","password":"SecretPassword123!","full_name":"Fashion Designer"}' \
  | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")

# 2. Verify /auth/me
curl -sS "https://<YOUR-FLY-APP-NAME>.fly.dev/auth/me" -H "Authorization: Bearer $TOKEN"

# 3. Fetch today's fashion drop
curl -sS "https://<YOUR-FLY-APP-NAME>.fly.dev/fashion/today"

# 4. Request AI Visual Remix
curl -sS -X POST "https://<YOUR-FLY-APP-NAME>.fly.dev/fashion/remix" \
  -H "Content-Type: application/json" \
  -d '{"outfit_id": 1, "tweak_prompt": "Swap bouclé wool for waterproof ripstop nylon"}'
```

Verify in **Supabase Dashboard -> Table Editor** that tables and rows are properly populated.

---

## 4. Flutter Android Build with Cloud Backend

The Flutter mobile app supports dynamic backend URL injection via `--dart-define=API_BASE_URL=...`.

### 4.1 Run Debug Mode on Phone against Cloud Backend
```bash
cd mobile
flutter run --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```

### 4.2 Build Standalone Release APK
```bash
cd mobile
flutter build apk --release --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```
* Output: `mobile/build/app/outputs/flutter-apk/app-release.apk`
* Install via USB:
  ```bash
  adb install -r build/app/outputs/flutter-apk/app-release.apk
  ```

### 4.3 Build Play Store App Bundle (AAB)
```bash
cd mobile
flutter build appbundle --release --dart-define=API_BASE_URL=https://<YOUR-FLY-APP-NAME>.fly.dev
```
* Output: `mobile/build/app/outputs/bundle/release/app-release.aab`

---

## 5. Automated GitHub Actions CI/CD

To deploy automatically on every push to `master` / `main`:

1. Generate a Fly.io deploy token:
   ```bash
   fly tokens create deploy -x 999999h
   ```
2. In your GitHub repository, go to **Settings** -> **Secrets and variables** -> **Actions**.
3. Create a secret named **`FLY_API_TOKEN`** with the value of the deploy token.
4. The workflow in `.github/workflows/deploy.yml` will run pytest and deploy automatically upon push.

---

## 6. Rollback & Maintenance

### Rollback Fly.io Release
```bash
# View deployment history
fly releases

# Roll back to previous image version
fly deploy --image registry.fly.io/<YOUR-FLY-APP-NAME>:<PREVIOUS-TAG>
```

### View Live Backend Logs
```bash
fly logs
```

### Access Database Directly via CLI
```bash
psql "postgresql://postgres.[YOUR-PROJECT-REF]:[YOUR-PASSWORD]@aws-0-ap-northeast-2.pooler.supabase.com:6543/postgres?sslmode=require"
```
