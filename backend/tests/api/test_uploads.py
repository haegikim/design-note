import asyncio
import httpx
import pytest
from datetime import datetime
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


@pytest.fixture(scope="function")
def client():
    Base.metadata.create_all(bind=engine)

    async def override_get_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    c = CompatTestClient(app)
    try:
        yield c
    finally:
        app.dependency_overrides.clear()
        Base.metadata.drop_all(bind=engine)


def _auth_header(client):
    email = f"upload-{datetime.utcnow().timestamp()}@example.com"
    signup = client.post(
        "/auth/signup",
        json={"email": email, "password": "secret123"},
    )
    assert signup.status_code == 201
    token = signup.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


def test_presign_requires_auth(client):
    response = client.post(
        "/uploads/presign",
        json={"filename": "photo.jpg", "content_type": "image/jpeg"},
    )
    assert response.status_code == 401


def test_finalize_requires_auth(client):
    response = client.post(
        "/uploads/finalize",
        json={"storage_key": "uploads/abc.jpg"},
    )
    assert response.status_code == 401


def test_presign_returns_upload_info_for_authenticated_user(client):
    response = client.post(
        "/uploads/presign",
        headers=_auth_header(client),
        json={"filename": "photo.jpg", "content_type": "image/jpeg"},
    )

    assert response.status_code == 200
    data = response.json()
    assert data["storage_key"].startswith("uploads/")
    assert data["upload_url"]
    assert data["method"] == "PUT"


def test_finalize_returns_public_url_for_authenticated_user(client):
    auth_headers = _auth_header(client)
    presign = client.post(
        "/uploads/presign",
        headers=auth_headers,
        json={"filename": "photo.jpg", "content_type": "image/jpeg"},
    )
    storage_key = presign.json()["storage_key"]

    finalize = client.post(
        "/uploads/finalize",
        headers=auth_headers,
        json={"storage_key": storage_key},
    )

    assert finalize.status_code == 200
    data = finalize.json()
    assert data["storage_key"] == storage_key
    assert data["file_url"]


def test_finalize_denies_different_user_from_presign_owner(client):
    owner_headers = _auth_header(client)
    other_headers = _auth_header(client)
    presign = client.post(
        "/uploads/presign",
        headers=owner_headers,
        json={"filename": "photo.jpg", "content_type": "image/jpeg"},
    )
    storage_key = presign.json()["storage_key"]

    finalize = client.post(
        "/uploads/finalize",
        headers=other_headers,
        json={"storage_key": storage_key},
    )

    assert finalize.status_code in (401, 403)


def test_finalize_rejects_malformed_storage_key(client):
    auth_headers = _auth_header(client)
    response = client.post(
        "/uploads/finalize",
        headers=auth_headers,
        json={"storage_key": "uploads/../../etc/passwd"},
    )
    assert response.status_code == 400
