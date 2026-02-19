# Deployment Guide

## Scope
This guide covers production deployment for the FastAPI backend in this repo.

- Backend app: `backend/app/main.py`
- Health check: `GET /health`
- API docs: `GET /docs`
- Required env vars:
  - `JWT_SECRET_KEY`
  - `DATABASE_URL`

## 1. Prerequisites
- Linux server (Ubuntu 22.04+ recommended)
- Python 3.11+
- PostgreSQL 14+
- Reverse proxy (Nginx recommended)
- TLS certificate (Let's Encrypt recommended)

## 2. Provision App Directory
```bash
sudo mkdir -p /opt/design-note
sudo chown -R $USER:$USER /opt/design-note
cd /opt/design-note
git clone <YOUR_REPO_URL> .
```

## 3. Python Environment
```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
```

## 4. Environment Variables
Create `backend/.env`:

```dotenv
JWT_SECRET_KEY=<strong-random-secret>
DATABASE_URL=postgresql://<db_user>:<db_password>@<db_host>:5432/design_note
```

Notes:
- `JWT_SECRET_KEY` is mandatory. App startup fails without it.
- Do not use SQLite for production multi-user deployment.

## 5. Initialize Database Schema
This project currently uses SQLAlchemy models directly (no migration flow wired yet for runtime bootstrap in this repo).

```bash
cd /opt/design-note/backend
source .venv/bin/activate
PYTHONPATH=.. python -c "from backend.app.db.session import Base, engine; import backend.app.models.domain; Base.metadata.create_all(bind=engine)"
```

## 6. Run with Uvicorn (Smoke)
```bash
cd /opt/design-note/backend
source .venv/bin/activate
PYTHONPATH=.. uvicorn app.main:app --host 127.0.0.1 --port 8000
```

Verify:
```bash
curl -sS http://127.0.0.1:8000/health
curl -sS http://127.0.0.1:8000/
```

## 7. Run as systemd Service
Create `/etc/systemd/system/design-note-backend.service`:

```ini
[Unit]
Description=Design Note FastAPI Backend
After=network.target

[Service]
User=<your-linux-user>
WorkingDirectory=/opt/design-note/backend
EnvironmentFile=/opt/design-note/backend/.env
Environment=PYTHONPATH=/opt/design-note
ExecStart=/opt/design-note/backend/.venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
```

Enable/start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable design-note-backend
sudo systemctl start design-note-backend
sudo systemctl status design-note-backend
```

## 8. Nginx Reverse Proxy
Example `/etc/nginx/sites-available/design-note`:

```nginx
server {
    listen 80;
    server_name <api-domain>;

    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Enable:
```bash
sudo ln -s /etc/nginx/sites-available/design-note /etc/nginx/sites-enabled/design-note
sudo nginx -t
sudo systemctl reload nginx
```

## 9. TLS (Let's Encrypt)
```bash
sudo apt-get update
sudo apt-get install -y certbot python3-certbot-nginx
sudo certbot --nginx -d <api-domain>
```

## 10. Post-Deploy Verification
```bash
curl -sS https://<api-domain>/health
curl -sS https://<api-domain>/docs | head
```

Auth flow smoke test:
```bash
TOKEN=$(curl -sS -X POST "https://<api-domain>/auth/signup" \
  -H "Content-Type: application/json" \
  -d '{"email":"deploy-check@example.com","password":"StrongPass!123","full_name":"Deploy Check"}' \
  | python3 -c "import sys, json; print(json.load(sys.stdin)['access_token'])")

curl -sS "https://<api-domain>/auth/me" -H "Authorization: Bearer $TOKEN"
```

## 11. Production Hardening Checklist
- Restrict CORS origins in `backend/app/main.py` (`allow_origins` is currently `["*"]`).
- Run behind HTTPS only.
- Rotate `JWT_SECRET_KEY` via secret manager.
- Add DB backups (daily + retention policy).
- Add monitoring for:
  - `/health`
  - process restarts
  - error-rate and latency

## 12. Rollback
```bash
cd /opt/design-note
git log --oneline -n 5
git checkout <last-known-good-commit>
sudo systemctl restart design-note-backend
```

