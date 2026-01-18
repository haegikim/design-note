def test_search_places(client):
    response = client.get("/places/search?lat=37.5665&lng=126.9780")
    assert response.status_code == 200
    data = response.json()
    assert isinstance(data, list)
    assert len(data) > 0
    assert "name" in data[0]
    assert "address" in data[0]
