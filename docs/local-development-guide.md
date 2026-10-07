# Local Development & Laptop Run Guide

This guide explains how to run **all components** of the Design Note app (FastAPI backend + PostgreSQL + MinIO S3 + Flutter frontend) entirely on your laptop, **without requiring an Android phone or USB debugging**.

---

## Architecture for Local Run

```mermaid
%%{init: {'theme':'base','themeVariables':{'darkMode':true,'primaryColor':'#1f2a3a','primaryBorderColor':'#79c0ff','primaryTextColor':'#e6edf3','secondaryColor':'#30363d','tertiaryColor':'#21262d','lineColor':'#79c0ff','textColor':'#e6edf3','titleColor':'#e6edf3','clusterBkg':'#161b22','clusterBorder':'#3b82f6','edgeLabelBackground':'#161b22','actorBkg':'#1f2a3a','actorBorder':'#79c0ff','actorTextColor':'#e6edf3','actorLineColor':'#79c0ff','signalColor':'#79c0ff','signalTextColor':'#e6edf3','labelBoxBkgColor':'#1f2a3a','labelBoxBorderColor':'#79c0ff','labelTextColor':'#e6edf3','loopTextColor':'#e6edf3','noteBkgColor':'#30363d','noteTextColor':'#e6edf3','noteBorderColor':'#79c0ff','activationBkgColor':'#30363d','activationBorderColor':'#79c0ff','sequenceNumberColor':'#0d1117','classText':'#e6edf3'}}}%%
flowchart TD
    subgraph Frontend["💻 Frontend Options (Laptop)"]
        Chrome["🌐 Option A: Chrome Browser<br/>(Mobile Viewport Ctrl+Shift+M)"]
        LinuxDesktop["🖥️ Option B: Linux Desktop App<br/>(Native Window)"]
        WebStatic["📦 Option C: Static Web Server<br/>(http://127.0.0.1:5173)"]
    end

    subgraph Docker["🐳 Docker Compose Stack (Laptop)"]
        Nginx["🌐 Nginx Gateway<br/>(http://127.0.0.1:8080)"]
        FastAPI["🚀 FastAPI Backend<br/>(http://127.0.0.1:8000)"]
        Postgres[("🗄️ PostgreSQL 16<br/>(design_note db)")]
        MinIO["🪣 MinIO S3 Storage<br/>(Console: :9001)"]
    end

    Chrome -->|"REST API"| FastAPI
    LinuxDesktop -->|"REST API"| FastAPI
    WebStatic -->|"REST API"| FastAPI
    Nginx --> FastAPI
    Nginx --> MinIO
    FastAPI --> Postgres
    FastAPI --> MinIO
```

---

## Step 1: Start Backend & Dependencies

You can run the backend either with **Docker Compose (Recommended)** or via a lightweight Python process.

### Method A: Docker Compose (Recommended)
This runs the full production-parity stack locally: **PostgreSQL 16 + MinIO S3 Object Storage + FastAPI + Nginx**:

```bash
cd ~/kode/design-note
docker compose up -d
```

* **What starts:**
  * `db`: PostgreSQL 16 on port 5432 with persistent volume `postgres_data`.
  * `backend`: FastAPI with auto-table generation on [http://127.0.0.1:8000](http://127.0.0.1:8000) & Swagger docs at `/docs`.
  * `minio`: S3-compatible storage with Web Console at [http://127.0.0.1:9001](http://127.0.0.1:9001) (User: `admin` / Password: `password`).
  * `nginx`: Gateway on [http://127.0.0.1:8080](http://127.0.0.1:8080).

* **View Logs / Status:**
  ```bash
  docker compose ps
  docker compose logs -f backend
  ```

* **Stop the Stack:**
  ```bash
  docker compose down
  ```

---

### Method B: Lightweight Python Process (SQLite)
If you don't want to use Docker, run directly with Python and SQLite:

```bash
cd ~/kode/design-note/backend
export JWT_SECRET_KEY="local-dev-secret-key"
export DATABASE_URL="sqlite:///./design_note_local.db"
PYTHONPATH=.. uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

* Swagger API UI: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)
* Health check: [http://127.0.0.1:8000/health](http://127.0.0.1:8000/health)

---

## Step 2: Choose How to Run the Frontend (Terminal 2)

Choose whichever frontend option fits your workflow best:

### Option A: Google Chrome (Recommended for Speed & Responsive Testing)
Runs the app in Chrome with Flutter Web and full hot-reload support:

```bash
cd ~/kode/design-note/mobile
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

> **Pro-Tip for Mobile Viewport:**
> Once Chrome opens, press **F12** (Developer Tools), then press **Ctrl+Shift+M** (Cmd+Shift+M on macOS) to toggle the **Device Toolbar**. Select **iPhone 14 / Pixel 7** to experience the exact mobile frame dimensions and touch behavior.

---

### Option B: Native Linux Desktop Window
Runs the app as a native desktop application window:

```bash
cd ~/kode/design-note/mobile
flutter run -d linux --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

* Launches an independent GTK window on your desktop.
* Press `r` in the terminal for hot-reload or `R` for full restart.

---

### Option C: Production Web Build + Local Web Server
Builds the production-optimized web bundle and serves it locally:

```bash
# 1. Build web bundle
cd ~/kode/design-note/mobile
flutter build web --dart-define=API_BASE_URL=http://127.0.0.1:8000

# 2. Serve with the included script
cd ~/kode/design-note
bash scripts/serve-web.sh 5173
```

* Open [http://127.0.0.1:5173](http://127.0.0.1:5173) in any browser.

---

## Step 3: Quick 1-Step Starter Script

For convenience, you can start both backend and frontend together with the provided starter script:

```bash
bash scripts/run_local.sh
```

---

## Local Testing & Development Flow

1. **Sign Up / Log In:**
   * Create a local account (e.g. `student@designnote.local` / password `Password123!`).
   * The app will automatically save your local authentication session.
2. **Explore Today's Look:**
   * View the curated daily look, double-tap to zoom fabric details, and inspect the color palette and critique spark.
3. **AI Visual Remix:**
   * Tap **✨ Tweak & Visualize with AI**, input design modifications, and view Before vs. After results.
4. **Write Journal Critique:**
   * Write your critique with the attached look and claim your weekly streak points.

---

## Troubleshooting

| Issue | Cause | Solution |
| :--- | :--- | :--- |
| **`Connection refused` on API calls** | Backend is not running or on wrong port | Run `docker compose ps` or ensure `uvicorn` is running on `127.0.0.1:8000`. |
| **`CORS error` in Chrome console** | Browser blocked cross-origin request | `backend/app/main.py` has `CORSMiddleware` configured with `allow_origins=["*"]`. Verify backend was restarted. |
| **Linux desktop build error** | Missing Linux development packages | Run `sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev`. |
| **Port 8000 or 5432 already in use** | Another local process is holding the port | Run `fuser -k 8000/tcp` or stop existing local postgres services. |
