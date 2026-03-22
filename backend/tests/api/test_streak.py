from fastapi.testclient import TestClient
from backend.app.main import app
import pytest

client = TestClient(app)

def test_streak_status_compliant():
    # Mock entries: Mon, Tue, Wed, Thu of the current week
    # Assuming "current week" is Jan 12-18, 2026 (Mon-Sun)
    payload = {
        "user_id": 1,
        "entries": [
            "2026-01-12T10:00:00",
            "2026-01-13T10:00:00",
            "2026-01-14T10:00:00",
            "2026-01-15T10:00:00"
        ],
        "current_date": "2026-01-15T12:00:00"
    }
    response = client.post("/api/v1/journals/streak-check", json=payload)
    assert response.status_code == 200
    assert response.json()["is_compliant"] is True

def test_streak_status_violation_consecutive():
    # Missed Mon, Tue, Wed, Thu -> Violation on Thu
    payload = {
        "user_id": 1,
        "entries": [],
        "current_date": "2026-01-15T12:00:00"
    }
    response = client.post("/api/v1/journals/streak-check", json=payload)
    assert response.status_code == 200
    assert response.json()["is_compliant"] is False
    assert "consecutive_misses" in response.json()["reasons"]

def test_streak_status_violation_weekly_count():
    # Sun evening, only 3 entries -> Violation
    payload = {
        "user_id": 1,
        "entries": [
            "2026-01-12T10:00:00",
            "2026-01-13T10:00:00",
            "2026-01-14T10:00:00"
        ],
        "current_date": "2026-01-18T23:00:00"
    }
    response = client.post("/api/v1/journals/streak-check", json=payload)
    assert response.status_code == 200
    assert response.json()["is_compliant"] is False
    assert "weekly_count" in response.json()["reasons"]
