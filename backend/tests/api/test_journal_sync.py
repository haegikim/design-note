from backend.app.models.domain import JournalEntry
import uuid

def test_create_journal_entry_idempotency(client, db_session):
    client_id = str(uuid.uuid4())
    payload = {
        "entry_date": "2026-01-18T10:00:00",
        "good_text": "First submit",
        "bad_text": "None",
        "proposed_change_text": "None",
        "client_entry_id": client_id
    }

    # First submission
    response1 = client.post("/journals/", json=payload)
    assert response1.status_code == 200
    id1 = response1.json()["id"]

    # Second submission (simulate retry)
    response2 = client.post("/journals/", json=payload)
    assert response2.status_code == 200
    id2 = response2.json()["id"]

    # IDs should be identical (no duplicate created)
    assert id1 == id2
    
    # DB count check
    count = db_session.query(JournalEntry).filter(JournalEntry.client_entry_id == client_id).count()
    assert count == 1
