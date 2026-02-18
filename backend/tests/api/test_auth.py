import pytest
from fastapi import HTTPException

from backend.app.api.auth import _get_current_user, me, signin, signup
from backend.app.models.domain import User
from backend.app.schemas.auth import SignInRequest, SignUpRequest


def test_signup_creates_user_and_returns_token(db_session):
    payload = SignUpRequest(email="alice@example.com", password="secret123", full_name="Alice")

    response = signup(payload, db_session)

    assert response.token_type == "bearer"
    assert isinstance(response.access_token, str)
    assert response.access_token

    user = db_session.query(User).filter(User.email == payload.email).first()
    assert user is not None
    assert user.full_name == "Alice"
    assert user.hashed_password != payload.password


def test_signup_duplicate_email_returns_400(db_session):
    payload = SignUpRequest(email="dup@example.com", password="secret123")

    signup(payload, db_session)

    with pytest.raises(HTTPException) as exc:
        signup(payload, db_session)
    assert exc.value.status_code == 400


def test_signin_returns_token_for_valid_credentials(db_session):
    signup_payload = SignUpRequest(email="bob@example.com", password="secret123")
    signup(signup_payload, db_session)

    response = signin(SignInRequest(email="bob@example.com", password="secret123"), db_session)

    assert response.token_type == "bearer"
    assert isinstance(response.access_token, str)
    assert response.access_token


def test_signin_rejects_invalid_credentials(db_session):
    signup_payload = SignUpRequest(email="cindy@example.com", password="secret123")
    signup(signup_payload, db_session)

    with pytest.raises(HTTPException) as exc:
        signin(SignInRequest(email="cindy@example.com", password="wrong-password"), db_session)
    assert exc.value.status_code == 401


def test_me_returns_current_user_for_valid_token(db_session):
    signup_payload = SignUpRequest(email="dan@example.com", password="secret123", full_name="Dan")
    signup_response = signup(signup_payload, db_session)
    current_user = _get_current_user(signup_response.access_token, db_session)
    response = me(current_user)

    assert response.email == signup_payload.email
    assert response.full_name == signup_payload.full_name
