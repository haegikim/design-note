from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from typing import List, Optional, Annotated
from ..db.session import get_db
from ..schemas.fashion import (
    DailyOutfitResponse,
    WeeklyThemeResponse,
    AIRemixRequest,
    AIRemixResponse,
    RemixQuotaResponse,
)
from ..services.fashion_curator import FashionCuratorService
from ..services.remix_service import RemixService
from ..models.domain import DailyOutfit, User, AIRemix
from ..core.config import settings
from .auth import _get_current_user_optional

router = APIRouter(prefix="/fashion", tags=["fashion"])


def _resolve_user(
    current_user: Annotated[Optional[User], Depends(_get_current_user_optional)],
    db: Annotated[Session, Depends(get_db)],
) -> User:
    if current_user:
        return current_user
    user = db.query(User).first()
    if not user:
        user = User(email="pilot_student@example.com", hashed_password="dev", full_name="Pilot Student")
        db.add(user)
        db.commit()
        db.refresh(user)
    return user


@router.get("/today", response_model=DailyOutfitResponse)
def get_today_outfit(
    target_date: Optional[str] = Query(None, description="Optional YYYY-MM-DD date"),
    db: Session = Depends(get_db)
):
    outfit = FashionCuratorService.get_or_create_daily_outfit(db, target_date)
    return outfit

@router.get("/weekly", response_model=WeeklyThemeResponse)
def get_weekly_theme(
    target_date: Optional[str] = Query(None, description="Optional YYYY-MM-DD date within target week"),
    db: Session = Depends(get_db)
):
    return FashionCuratorService.get_weekly_theme_summary(db, target_date)

@router.get("/feed", response_model=List[DailyOutfitResponse])
def get_fashion_feed(
    limit: int = Query(10, ge=1, le=50),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db)
):
    return FashionCuratorService.get_feed(db, limit, offset)

@router.get("/remix/quota", response_model=RemixQuotaResponse)
def get_remix_quota(
    db: Session = Depends(get_db),
    user: User = Depends(_resolve_user),
):
    used, remaining = RemixService.get_user_quota(db, user.id)
    return RemixQuotaResponse(
        daily_limit=settings.REMIX_DAILY_LIMIT_PER_USER,
        used_today=used,
        remaining=remaining,
    )

@router.get("/{outfit_date}", response_model=DailyOutfitResponse)
def get_outfit_by_date(outfit_date: str, db: Session = Depends(get_db)):
    outfit = db.query(DailyOutfit).filter(DailyOutfit.date == outfit_date).first()
    if not outfit:
        raise HTTPException(status_code=404, detail=f"No outfit found for date {outfit_date}")
    return outfit

@router.post("/remix", response_model=AIRemixResponse)
def create_visual_remix(
    request: AIRemixRequest,
    db: Session = Depends(get_db),
    user: User = Depends(_resolve_user),
):
    outfit = db.query(DailyOutfit).filter(DailyOutfit.id == request.outfit_id).first()
    if not outfit:
        raise HTTPException(status_code=404, detail="Daily outfit not found")
    
    return RemixService.generate_remix(
        db=db,
        user=user,
        outfit=outfit,
        tweak_prompt=request.tweak_prompt,
        preset_style=request.preset_style,
    )
