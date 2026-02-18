import asyncio
import importlib
import httpx
import os
import pytest
from fastapi.testclient import TestClient
from sqlalchemy.exc import IntegrityError
from sqlalchemy import create_engine
from sqlalchemy.orm import Session as SASession
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

os.environ.setdefault("JWT_SECRET_KEY", "test-secret-key")

from backend.app.db.session import Base
from backend.app.db.session import get_db
from backend.app.main import app

engine = create_engine(
    "sqlite:///:memory:",
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class CompatTestClient(TestClient):
    """Fallback request path because TestClient transport hangs in this sandbox."""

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


def test_signup_success_and_duplicate_email_failure(client):
    payload = {"email": "alice@example.com", "password": "secret123", "full_name": "Alice"}

    response = client.post("/auth/signup", json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["token_type"] == "bearer"
    assert data["access_token"]

    duplicate = client.post("/auth/signup", json=payload)
    assert duplicate.status_code == 400


def test_signup_duplicate_email_race_on_commit_returns_400(client, monkeypatch):
    original_commit = SASession.commit

    def raise_integrity_error(self):
        raise IntegrityError("INSERT INTO users ...", {}, Exception("UNIQUE constraint failed: users.email"))

    monkeypatch.setattr(SASession, "commit", raise_integrity_error)
    payload = {"email": "race@example.com", "password": "secret123", "full_name": "Race"}
    response = client.post("/auth/signup", json=payload)
    monkeypatch.setattr(SASession, "commit", original_commit)

    assert response.status_code == 400
    assert "email" in response.json()["detail"].lower()


def test_signin_success_and_invalid_credentials_failure(client):
    signup_payload = {"email": "bob@example.com", "password": "secret123"}
    client.post("/auth/signup", json=signup_payload)

    signin = client.post("/auth/signin", json=signup_payload)
    assert signin.status_code == 200
    token_data = signin.json()
    assert token_data["token_type"] == "bearer"
    assert token_data["access_token"]

    invalid = client.post(
        "/auth/signin",
        json={"email": "bob@example.com", "password": "wrong-password"},
    )
    assert invalid.status_code == 401


def test_me_success_and_unauthorized_without_or_invalid_token(client):
    signup_payload = {"email": "carol@example.com", "password": "secret123", "full_name": "Carol"}
    signup = client.post("/auth/signup", json=signup_payload)
    token = signup.json()["access_token"]

    me = client.get("/auth/me", headers={"Authorization": f"Bearer {token}"})
    assert me.status_code == 200
    me_data = me.json()
    assert me_data["email"] == signup_payload["email"]
    assert me_data["full_name"] == signup_payload["full_name"]

    missing = client.get("/auth/me")
    assert missing.status_code == 401

    invalid = client.get("/auth/me", headers={"Authorization": "Bearer invalid-token"})
    assert invalid.status_code == 401


def test_me_unauthorized_with_malformed_base64_token(client):
    signup_payload = {"email": "eve@example.com", "password": "secret123"}
    client.post("/auth/signup", json=signup_payload)

    malformed = client.get("/auth/me", headers={"Authorization": "Bearer a.b.!"})
    assert malformed.status_code == 401


def test_me_unauthorized_with_tampered_signature_token(client):
    signup_payload = {"email": "frank@example.com", "password": "secret123"}
    signup = client.post("/auth/signup", json=signup_payload)
    token = signup.json()["access_token"]
    header, payload, signature = token.split(".")
    tampered = signature[:-1] + ("A" if signature[-1] != "A" else "B")

    response = client.get("/auth/me", headers={"Authorization": f"Bearer {header}.{payload}.{tampered}"})
    assert response.status_code == 401


def test_auth_module_raises_when_secret_missing(monkeypatch):
    monkeypatch.delenv("JWT_SECRET_KEY", raising=False)
    with pytest.raises(RuntimeError):
        import backend.app.api.auth as auth_module
        importlib.reload(auth_module)
