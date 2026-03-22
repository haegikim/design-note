from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from typing import Annotated
from datetime import datetime, timedelta, date
from ..db.session import get_db
from ..models.domain import JournalEntry, User
from .auth import _get_current_user
from ..schemas.streaks import StreakStatusResponse

router = APIRouter(prefix="/streaks", tags=["streaks"])

@router.get("/status", response_model=StreakStatusResponse)
async def get_streak_status(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(_get_current_user)],
):
    """
    Get the current streak status for the user.
    Rules:
    - 4 entries per week (Monday to Sunday).
    - Max 3 consecutive grace days (misses).
    """
    # Fetch entries for the last 60 days to be safe
    today = date.today()
    start_date = today - timedelta(days=60)
    
    entries = (
        db.query(JournalEntry.entry_date)
        .filter(JournalEntry.user_id == current_user.id)
        .filter(JournalEntry.entry_date >= datetime.combine(start_date, datetime.min.time()))
        .order_by(JournalEntry.entry_date.desc())
        .all()
    )
    
    entry_dates = sorted(list(set([e.entry_date.date() for e in entries])))
    
    # 1. Weekly count check
    monday = today - timedelta(days=today.weekday())
    entries_this_week = [d for d in entry_dates if d >= monday]
    weekly_count = len(entries_this_week)
    target_remaining = max(0, 4 - weekly_count)
    
    # 2. Consecutive misses check (Grace days)
    consecutive_misses = 0
    temp_date = today
    # If today has no entry, we start counting misses from today
    # If today has an entry, misses is 0.
    
    # We check backwards from today to find the last break
    check_date = today
    while check_date >= start_date:
        if check_date in entry_dates:
            consecutive_misses = 0
        else:
            consecutive_misses += 1
            if consecutive_misses > 3:
                # Streak broken by consecutive misses
                break
        check_date -= timedelta(days=1)
    
    reasons = []
    if consecutive_misses > 3:
        reasons.append("consecutive_misses")
    
    # Weekly count violation
    is_sunday = today.weekday() == 6
    if is_sunday and weekly_count < 4:
        reasons.append("weekly_count")
    
    days_left = 6 - today.weekday()
    if weekly_count + days_left < 4:
         reasons.append("weekly_count_impossible")

    is_compliant = len(reasons) == 0
    
    # Calculate current_streak: number of consecutive days with entries (ignoring grace days for the count itself)
    # Or maybe it should be the number of days since the last break.
    # Let's just return the number of consecutive days with entries ending today or yesterday.
    current_streak = 0
    temp_date = today
    if today in entry_dates:
        while temp_date in entry_dates:
            current_streak += 1
            temp_date -= timedelta(days=1)
    elif (today - timedelta(days=1)) in entry_dates:
        temp_date = today - timedelta(days=1)
        while temp_date in entry_dates:
            current_streak += 1
            temp_date -= timedelta(days=1)
    
    return {
        "current_streak": current_streak,
        "weekly_count": weekly_count,
        "is_compliant": is_compliant,
        "target_remaining": target_remaining,
        "reasons": reasons
    }
