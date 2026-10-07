#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${JWT_SECRET_KEY:-}" ]]; then
  JWT_SECRET_KEY="$(python -c 'import secrets; print(secrets.token_urlsafe(48))')"
  export JWT_SECRET_KEY
  echo "[entrypoint] JWT_SECRET_KEY was not set. Generated an ephemeral key for this container run."
  echo "[entrypoint] Set JWT_SECRET_KEY explicitly in production to keep tokens valid across restarts."
fi

if [[ -z "${DATABASE_URL:-}" ]]; then
  echo "[entrypoint] DATABASE_URL is not set."
  exit 1
fi

python -c "from app.db.session import Base, engine; import app.models.domain; Base.metadata.create_all(bind=engine)"

exec "$@"

