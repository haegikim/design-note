import pytest
from backend.app.models.domain import DailyOutfit, JournalEntry

def test_get_today_outfit(client, db_session):
    response = client.get("/fashion/today")
    assert response.status_code == 200
    data = response.json()
    assert "title" in data
    assert "image_url" in data
    assert "critique_prompt" in data
    assert "materials" in data
    assert len(data["materials"]) > 0

def test_get_outfit_by_date(client, db_session):
    # First ensure a specific date is populated
    response_create = client.get("/fashion/today?target_date=2026-09-02")
    assert response_create.status_code == 200
    
    response_fetch = client.get("/fashion/2026-09-02")
    assert response_fetch.status_code == 200
    assert response_fetch.json()["date"] == "2026-09-02"

def test_get_fashion_feed(client, db_session):
    client.get("/fashion/today?target_date=2026-09-01")
    client.get("/fashion/today?target_date=2026-09-02")
    
    response = client.get("/fashion/feed?limit=5")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
    assert len(data) >= 2

def test_create_visual_remix(client, db_session):
    outfit_resp = client.get("/fashion/today?target_date=2026-09-02")
    outfit_id = outfit_resp.json()["id"]

    payload = {
        "outfit_id": outfit_id,
        "tweak_prompt": "Swap bouclé wool for waterproof ripstop nylon with asymmetric zip",
        "preset_style": "Technical Gorpcore"
    }

    response = client.post("/fashion/remix", json=payload)
    assert response.status_code == 200
    remix_data = response.json()
    assert "remixed_image_url" in remix_data
    assert "physics_analysis" in remix_data
    assert "predicted_materials" in remix_data

def test_journal_entry_with_outfit_and_remix(client, db_session):
    outfit_resp = client.get("/fashion/today?target_date=2026-09-02")
    outfit_id = outfit_resp.json()["id"]

    # Register user to get auth token
    signup_resp = client.post("/auth/signup", json={
        "email": "fashion_student@example.com",
        "password": "strong_password123",
        "full_name": "Fashion Student"
    })
    assert signup_resp.status_code == 201
    token = signup_resp.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    payload = {
        "entry_date": "2026-09-02T10:00:00",
        "good_text": "Exquisite shoulder line and texture volume.",
        "bad_text": "Sleeve cuffs restrict wrist movement.",
        "proposed_change_text": "Swap to ripstop nylon with raglan sleeves.",
        "outfit_id": outfit_id,
        "remix_image_url": "https://images.unsplash.com/photo-1509631179647-0177331693ae?auto=format&fit=crop&w=1200&q=85"
    }

    resp = client.post("/journals/", json=payload, headers=headers)
    assert resp.status_code == 200
    entry_data = resp.json()
    assert entry_data["outfit_id"] == outfit_id
    assert entry_data["remix_image_url"] is not None

def test_get_weekly_theme(client, db_session):
    response = client.get("/fashion/weekly?target_date=2026-09-02")
    assert response.status_code == 200
    data = response.json()
    assert "week_number" in data
    assert "weekly_theme" in data
    assert "daily_outfits" in data
    assert len(data["daily_outfits"]) == 7
    assert data["look_of_the_week"] is not None
    assert data["look_of_the_week"]["is_look_of_the_week"] is True


def test_remix_quota_and_limit(client, db_session, monkeypatch):
    signup_resp = client.post("/auth/signup", json={
        "email": "quota_student@example.com",
        "password": "strong_password123",
        "full_name": "Quota Student"
    })
    token = signup_resp.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    quota_resp = client.get("/fashion/remix/quota", headers=headers)
    assert quota_resp.status_code == 200
    quota_data = quota_resp.json()
    assert quota_data["daily_limit"] == 5
    assert quota_data["used_today"] == 0
    assert quota_data["remaining"] == 5

    outfit_resp = client.get("/fashion/today?target_date=2026-09-02")
    outfit_id = outfit_resp.json()["id"]

    from backend.app.services.remix_service import RemixService
    monkeypatch.setattr(RemixService, "_call_image_edit", lambda *args, **kwargs: "fake_b64")

    for i in range(5):
        resp = client.post(
            "/fashion/remix",
            json={"outfit_id": outfit_id, "tweak_prompt": f"Tweak {i}"},
            headers=headers
        )
        assert resp.status_code == 200

    quota_resp = client.get("/fashion/remix/quota", headers=headers)
    assert quota_resp.json()["remaining"] == 0

    excess_resp = client.post(
        "/fashion/remix",
        json={"outfit_id": outfit_id, "tweak_prompt": "Exceed limit"},
        headers=headers
    )
    assert excess_resp.status_code == 429


def test_weekly_theme_database_model_and_resolution(db_session):
    from backend.app.models.domain import WeeklyTheme
    from backend.app.services.fashion_curator import FashionCuratorService

    custom_theme = WeeklyTheme(
        iso_year=2026,
        week_number=45,
        title="Bioluminescent Textiles & Algae Leather",
        description="Exploration of living dyes and low-impact bio-materials.",
        status="published"
    )
    db_session.add(custom_theme)
    db_session.commit()

    # Query date in week 45 of 2026 (Nov 4, 2026 is Wed of week 45)
    summary = FashionCuratorService.get_weekly_theme_summary(db_session, "2026-11-04")
    assert summary["weekly_theme"] == "Bioluminescent Textiles & Algae Leather"
    assert "low-impact bio-materials" in summary["theme_description"]


def test_custom_scheduled_look_precedence(client, db_session):
    from backend.app.models.domain import DailyOutfit

    custom_look = DailyOutfit(
        date="2026-10-20",
        title="Bespoke Hand-Dyed Indigo Haori",
        image_url="https://example.com/indigo.jpg",
        category="Heritage Textiles",
        critique_prompt="Examine the natural fermentation indigo gradient.",
        weekly_theme="Artisanal Heritage Techniques",
        week_number=43,
        is_look_of_the_week=False
    )
    db_session.add(custom_look)
    db_session.commit()

    resp = client.get("/fashion/today?target_date=2026-10-20")
    assert resp.status_code == 200
    data = resp.json()
    assert data["title"] == "Bespoke Hand-Dyed Indigo Haori"
    assert data["category"] == "Heritage Textiles"



