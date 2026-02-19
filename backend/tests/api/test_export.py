from datetime import datetime
import asyncio

import httpx
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from backend.app.db.session import Base, get_db
from backend.app.main import app

engine = create_engine(
    "sqlite:///:memory:",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class CompatTestClient(TestClient):
    def request(self, method, url, **kwargs):
        async def _request():
            transport = httpx.ASGITransport(app=self.app)
            async with httpx.AsyncClient(transport=transport, base_url="http://testserver") as client:
                return await client.request(method, url, **kwargs)

        return asyncio.run(_request())


def _auth_header(client, email_prefix="export"):
    email = f"{email_prefix}-{datetime.utcnow().timestamp()}@example.com"
    signup = client.post(
        "/auth/signup",
        json={"email": email, "password": "secret123", "full_name": "Export User"},
    )
    assert signup.status_code == 201
    token = signup.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def _create_entry(client, auth_header, good_text):
    payload = {
        "entry_date": "2026-02-18T10:00:00",
        "good_text": good_text,
        "bad_text": "needs work",
        "proposed_change_text": "improve spacing",
        "lat": 37.5665,
        "lng": 126.9780,
    }
    response = client.post("/journals/", json=payload, headers=auth_header)
    assert response.status_code == 200


def test_export_csv_requires_auth(client):
    response = client.get("/export/csv")
    assert response.status_code == 401


def test_export_csv_contains_only_current_user_entries(client):
    user_a = _auth_header(client, "user-a")
    user_b = _auth_header(client, "user-b")
    _create_entry(client, user_a, "A entry")
    _create_entry(client, user_b, "B entry")

    response = client.get("/export/csv", headers=user_a)

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("text/csv")
    body = response.text
    assert "good_text" in body
    assert "A entry" in body
    assert "B entry" not in body

