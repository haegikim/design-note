import anyio
import httpx
from fastapi.testclient import TestClient

from backend.app.main import app


class CompatTestClient(TestClient):
    """Fallback request path because TestClient transport hangs in this sandbox."""

    def request(self, method, url, **kwargs):
        async def _request():
            transport = httpx.ASGITransport(app=self.app)
            async with httpx.AsyncClient(transport=transport, base_url="http://testserver") as client:
                return await client.request(method, url, **kwargs)

        return anyio.run(_request)


def test_signup_success_and_duplicate_email_failure():
    client = CompatTestClient(app)
    payload = {"email": "alice@example.com", "password": "secret123", "full_name": "Alice"}

    response = client.post("/auth/signup", json=payload)
    assert response.status_code == 201
    data = response.json()
    assert data["token_type"] == "bearer"
    assert data["access_token"]

    duplicate = client.post("/auth/signup", json=payload)
    assert duplicate.status_code == 400


def test_signin_success_and_invalid_credentials_failure():
    client = CompatTestClient(app)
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


def test_me_success_and_unauthorized_without_or_invalid_token():
    client = CompatTestClient(app)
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
