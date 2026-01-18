from backend.app.models.domain import JournalEntry
from backend.app.main import app

# Mock data
valid_payload = {
    "entry_date": "2026-01-18T10:00:00",
    "good_text": "Great ergonomics",
    "bad_text": "Poor material choice",
    "proposed_change_text": "Use aluminum",
    "lat": 37.5665,
    "lng": 126.9780
}

def test_create_journal_entry_success(client, db_session):
    response = client.post("/journals/", json=valid_payload)
    assert response.status_code == 200
    data = response.json()
    assert data["good_text"] == "Great ergonomics"
    assert data["status"] == "submitted"
    assert "id" in data

    # Verify persistence in DB
    entry = db_session.query(JournalEntry).filter(JournalEntry.id == data["id"]).first()
    assert entry is not None
    assert entry.good_text == "Great ergonomics"

def test_create_journal_entry_missing_mandatory_fields(client):
    # Missing 'good_text'
    invalid_payload = valid_payload.copy()
    del invalid_payload["good_text"]
    
    response = client.post("/journals/", json=invalid_payload)
    # Expect 422 Unprocessable Entity (Validation Error)
    assert response.status_code == 422

def test_create_journal_entry_empty_strings(client):
    # Empty string should also be rejected if we enforce min_length in schema
    invalid_payload = valid_payload.copy()
    invalid_payload["good_text"] = ""
    
    response = client.post("/journals/", json=invalid_payload)
    assert response.status_code == 422
