from fastapi import APIRouter
from typing import List, Optional
from pydantic import BaseModel, Field

router = APIRouter(
    prefix="/places",
    tags=["places"]
)

class Place(BaseModel):
    id: str = Field(..., description="Unique identifier for the place")
    name: str = Field(..., description="The name of the place")
    address: str = Field(..., description="Full address of the place")
    category: str = Field(..., description="Category of the place (e.g., Museum, Architecture)")
    lat: float = Field(..., description="Latitude coordinate")
    lng: float = Field(..., description="Longitude coordinate")

@router.get("/search", response_model=List[Place])
def search_places(lat: float, lng: float, query: Optional[str] = None):
    """
    Search for places near a specific location.

    This endpoint allows searching for places based on latitude and longitude.
    Optionally, a text query can be provided to filter results by name or category.
    Currently returns mock data focused on design hotspots in Seoul.
    """
    # Mock Data for Korea
    return [
        Place(
            id="1",
            name="Dongdaemun Design Plaza",
            address="281 Eulji-ro, Jung-gu, Seoul",
            category="Architecture",
            lat=37.5665,
            lng=126.9780
        ),
        Place(
            id="2",
            name="Leeum Museum of Art",
            address="60-16 Itaewon-ro 55-gil, Yongsan-gu, Seoul",
            category="Museum",
            lat=37.5360,
            lng=127.0010
        ),
        Place(
            id="3",
            name="Hyundai Motorstudio Seoul",
            address="538 Eonju-ro, Gangnam-gu, Seoul",
            category="Showroom",
            lat=37.5200,
            lng=127.0300
        )
    ]
