from pydantic import BaseModel, Field, ConfigDict
from datetime import datetime
from typing import Optional, List

class JournalImageSchema(BaseModel):
    storage_key: str
    thumb_key: Optional[str] = None
    width: Optional[int] = None
    height: Optional[int] = None
    
    model_config = ConfigDict(from_attributes=True)

class JournalImageCreate(BaseModel):
    storage_key: str
    thumb_key: Optional[str] = None
    width: Optional[int] = None
    height: Optional[int] = None

class JournalEntryBase(BaseModel):
    entry_date: datetime
    client_entry_id: Optional[str] = None
    lat: Optional[float] = None
    lng: Optional[float] = None
    venue_name: Optional[str] = None
    good_text: str = Field(..., min_length=1)
    bad_text: str = Field(..., min_length=1)
    proposed_change_text: str = Field(..., min_length=1)
    ratings: Optional[dict] = None
    outfit_id: Optional[int] = None
    remix_image_url: Optional[str] = None

class JournalEntryCreate(JournalEntryBase):

    images: List[JournalImageCreate] = []

class JournalEntryResponse(JournalEntryBase):
    id: int
    user_id: int
    created_at: datetime
    updated_at: Optional[datetime] = None
    status: str
    images: List[JournalImageSchema] = []

    model_config = ConfigDict(from_attributes=True)

class StreakCheckRequest(BaseModel):
    user_id: int
    entries: List[datetime]
    current_date: datetime

class StreakCheckResponse(BaseModel):
    is_compliant: bool
    reasons: List[str]
    consecutive_misses: int
    weekly_count: int
