from datetime import datetime
import asyncio

import httpx
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from backend.app.db.session import Base, get_db
from backend.app.main import app
from backend.app.models.domain import JournalEntry

# Mock data
valid_payload = {
    "entry_date": "2026-01-18T10:00:00",
    "good_text": "Great ergonomics",
    "bad_text": "Poor material choice",
    "proposed_change_text": "Use aluminum",
    "lat": 37.5665,
    "lng": 126.9780,
}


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


@pytest.fixture(scope="function")
def db_session():
    Base.metadata.create_all(bind=engine)
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()
        Base.metadata.drop_all(bind=engine)


@pytest.fixture(scope="function")
def client(db_session):
    async def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db
    c = CompatTestClient(app)
    try:
        yield c
    finally:
        app.dependency_overrides.clear()


def _auth_header(client):
    email = f"user-{datetime.utcnow().timestamp()}@example.com"
    response = client.post(
        "/auth/signup",
        json={"email": email, "password": "secret123", "full_name": "Journal User"},
    )
    assert response.status_code == 201
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def _auth_header_for_email(client, email):
    response = client.post(
        "/auth/signup",
        json={"email": email, "password": "secret123", "full_name": "Journal User"},
    )
    assert response.status_code == 201
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def test_create_journal_entry_requires_auth(client):
    response = client.post("/journals/", json=valid_payload)
    assert response.status_code == 401


def test_create_journal_entry_success(client, db_session):
    response = client.post("/journals/", json=valid_payload, headers=_auth_header(client))
    assert response.status_code == 200
    data = response.json()
    assert data["good_text"] == "Great ergonomics"
    assert data["status"] == "submitted"
    assert "id" in data

    # Verify persistence in DB
    entry = db_session.query(JournalEntry).filter(JournalEntry.id == data["id"]).first()
    assert entry is not None
    assert entry.good_text == "Great ergonomics"


def test_create_journal_entry_with_image_metadata(client, db_session):
    payload = {
        **valid_payload,
        "images": [
            {"storage_key": "journal/1.jpg", "thumb_key": "journal/thumb_1.jpg", "width": 1200, "height": 900}
        ],
    }
    response = client.post("/journals/", json=payload, headers=_auth_header(client))
    assert response.status_code == 200
    data = response.json()
    assert len(data["images"]) == 1
    assert data["images"][0]["storage_key"] == "journal/1.jpg"

    entry = db_session.query(JournalEntry).filter(JournalEntry.id == data["id"]).first()
    assert entry is not None
    assert len(entry.images) == 1
    assert entry.images[0].storage_key == "journal/1.jpg"


def test_idempotency_is_scoped_per_user(client):
    payload = {**valid_payload, "client_entry_id": "shared-client-id-1"}
    user_a_headers = _auth_header_for_email(client, "user-a@example.com")
    user_b_headers = _auth_header_for_email(client, "user-b@example.com")

    a_first = client.post("/journals/", json=payload, headers=user_a_headers)
    assert a_first.status_code == 200

    b_first = client.post("/journals/", json=payload, headers=user_b_headers)
    assert b_first.status_code == 200
    assert b_first.json()["id"] != a_first.json()["id"]
    assert b_first.json()["user_id"] != a_first.json()["user_id"]


def test_create_journal_entry_missing_mandatory_fields(client):
    # Missing 'good_text'
    invalid_payload = valid_payload.copy()
    del invalid_payload["good_text"]
    
    response = client.post("/journals/", json=invalid_payload, headers=_auth_header(client))
    # Expect 422 Unprocessable Entity (Validation Error)
    assert response.status_code == 422


def test_create_journal_entry_empty_strings(client):
    # Empty string should also be rejected if we enforce min_length in schema
    invalid_payload = valid_payload.copy()
    invalid_payload["good_text"] = ""
    
    response = client.post("/journals/", json=invalid_payload, headers=_auth_header(client))
    assert response.status_code == 422
