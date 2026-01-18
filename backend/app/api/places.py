from fastapi import APIRouter
from typing import List, Optional
from pydantic import BaseModel

router = APIRouter(
    prefix="/places",
    tags=["places"]
)

class Place(BaseModel):
    id: str
    name: str
    address: str
    category: str
    lat: float
    lng: float

@router.get("/search", response_model=List[Place])
def search_places(lat: float, lng: float, query: Optional[str] = None):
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
