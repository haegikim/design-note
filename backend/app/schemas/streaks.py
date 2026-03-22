from pydantic import BaseModel
from typing import List

class StreakStatusResponse(BaseModel):
    current_streak: int
    weekly_count: int
    is_compliant: bool
    target_remaining: int
    reasons: List[str]
