from pydantic import BaseModel, ConfigDict
from typing import Optional, List, Dict, Any
from datetime import datetime

class MaterialItem(BaseModel):
    name: str
    weight: Optional[str] = None
    location: Optional[str] = None

class DailyOutfitBase(BaseModel):
    date: str
    title: str
    image_url: str
    thumbnail_url: Optional[str] = None
    category: str = "Tailoring & Wool"
    designer_or_source: Optional[str] = None
    materials: Optional[List[Dict[str, Any]]] = None
    palette: Optional[List[str]] = None
    critique_prompt: str
    ai_analysis: Optional[Dict[str, Any]] = None
    weekly_theme: Optional[str] = None
    week_number: Optional[int] = None
    is_look_of_the_week: bool = False
    curator_note: Optional[str] = None

class DailyOutfitCreate(DailyOutfitBase):
    pass

class DailyOutfitResponse(DailyOutfitBase):
    id: int
    created_at: Optional[datetime] = None

    model_config = ConfigDict(from_attributes=True)

class WeeklyThemeResponse(BaseModel):
    week_number: int
    weekly_theme: str
    theme_description: str
    look_of_the_week: Optional[DailyOutfitResponse] = None
    daily_outfits: List[DailyOutfitResponse]

class AIRemixRequest(BaseModel):
    outfit_id: int
    tweak_prompt: str
    preset_style: Optional[str] = None

class AIRemixResponse(BaseModel):
    id: Optional[int] = None
    remix_id: Optional[int] = None
    original_image_url: str
    remixed_image_url: str
    tweak_prompt: str
    physics_analysis: Optional[str] = None
    predicted_materials: Optional[List[str]] = None

class RemixQuotaResponse(BaseModel):
    daily_limit: int
    used_today: int
    remaining: int