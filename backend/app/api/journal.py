from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy.orm import Session
from typing import List, Annotated
from ..schemas.journal import JournalEntryCreate, JournalEntryResponse, StreakCheckRequest, StreakCheckResponse
from ..models.domain import JournalEntry, JournalImage, User
from ..db.session import get_db
from .auth import _get_current_user
from ..services.storage import StorageService, get_storage_service
from datetime import datetime, timedelta
import markdown2
import pdfkit

router = APIRouter(
    prefix="/journals",
    tags=["journals"]
)

@router.get("/export")
async def export_journal(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(_get_current_user)],
    storage_service: Annotated[StorageService, Depends(get_storage_service)],
    format: str = "markdown",
):
    """
    Export all journal entries for the current user as Markdown or PDF.
    """
    entries = (
        db.query(JournalEntry)
        .filter(JournalEntry.user_id == current_user.id)
        .order_by(JournalEntry.entry_date.asc())
        .all()
    )

    md_content = f"# Journal for {current_user.email}\n\n"
    for entry in entries:
        md_content += f"## {entry.entry_date.strftime('%Y-%m-%d %H:%M')}\n"
        if entry.venue_name:
            md_content += f"**Venue:** {entry.venue_name}\n\n"
        md_content += f"### Good\n{entry.good_text}\n\n"
        md_content += f"### Bad\n{entry.bad_text}\n\n"
        md_content += f"### Proposed Change\n{entry.proposed_change_text}\n\n"
        if entry.images:
            md_content += "### Images\n"
            for img in entry.images:
                image_url = storage_service.generate_presigned_get_url(img.storage_key)
                md_content += f"- ![Image]({image_url})\n"
            md_content += "\n"
        md_content += "---\n\n"

    if format == "pdf":
        html = markdown2.markdown(md_content)
        # pdfkit might fail if wkhtmltopdf is not installed, but we assume it is as per task
        try:
            pdf = pdfkit.from_string(html, False)
            return Response(
                content=pdf,
                media_type="application/pdf",
                headers={"Content-Disposition": 'attachment; filename="journal_export.pdf"'},
            )
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"PDF generation failed: {str(e)}")
    else:
        return Response(
            content=md_content,
            media_type="text/markdown",
            headers={"Content-Disposition": 'attachment; filename="journal_export.md"'},
        )

@router.post("/", response_model=JournalEntryResponse)
async def create_journal_entry(
    entry: JournalEntryCreate, 
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(_get_current_user)],
):
    """
    Create a new journal entry.

    This endpoint records a new journal entry for the user. It includes an idempotency check
    based on the `client_entry_id` to prevent duplicate submissions from the client.
    """
    return await _sync_journal_entry(entry, db, current_user)

@router.post("/sync", response_model=JournalEntryResponse)
async def sync_journal_entry(
    entry: JournalEntryCreate,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(_get_current_user)],
):
    """
    Sync a journal entry. Alias for create_journal_entry.
    """
    return await _sync_journal_entry(entry, db, current_user)

async def _sync_journal_entry(
    entry: JournalEntryCreate,
    db: Session,
    current_user: User,
):
    # 1. Check for Idempotency
    if entry.client_entry_id:
        existing = db.query(JournalEntry).filter(
            JournalEntry.user_id == current_user.id,
            JournalEntry.client_entry_id == entry.client_entry_id,
        ).first()
        if existing:
            return existing

    payload = entry.model_dump(exclude={"images"})

    # 2. Create the DB object
    try:
        db_entry = JournalEntry(
            user_id=current_user.id,
            status="submitted",
            **payload
        )
        db.add(db_entry)
        db.flush()

        if entry.images:
            db_images = [JournalImage(entry_id=db_entry.id, **img.model_dump()) for img in entry.images]
            db.add_all(db_images)

        db.commit()
        db.refresh(db_entry)
        return db_entry
    except Exception:
        db.rollback()
        raise

@router.post("/streak-check", response_model=StreakCheckResponse)
def check_streak(data: StreakCheckRequest):
    """
    Check if the user's journal streak is compliant with the rules.

    This endpoint evaluates a list of journal entry dates against a set of compliance rules:
    - **Weekly Count**: Must have at least 4 entries per week.
    - **Consecutive Misses**: Cannot miss more than 3 days in a row.
    """
    entries = sorted([d.date() for d in data.entries])
    current_date = data.current_date.date()
    
    # Calculate Monday of the current week
    monday = current_date - timedelta(days=current_date.weekday())
    
    # 1. Weekly count check
    entries_this_week = [d for d in entries if d >= monday and d <= monday + timedelta(days=6)]
    weekly_count = len(set(entries_this_week))
    
    # 2. Consecutive misses check
    # Check from the start of the week or a reasonable window
    consecutive_misses = 0
    max_consecutive = 0
    
    check_start = monday
    temp_date = check_start
    while temp_date <= current_date:
        if temp_date in entries:
            consecutive_misses = 0
        else:
            consecutive_misses += 1
            max_consecutive = max(max_consecutive, consecutive_misses)
        temp_date += timedelta(days=1)
    
    reasons = []
    if max_consecutive >= 4:
        reasons.append("consecutive_misses")
    
    # Weekly count violation only matters if the week is over or it's impossible to reach 4
    # But for simplicity per the test: if it's Sun and count < 4, it's a violation.
    is_sunday = current_date.weekday() == 6
    if is_sunday and weekly_count < 4:
        reasons.append("weekly_count")
    
    # Also check if it's even possible to reach 4 entries if we are mid-week
    days_left = 6 - current_date.weekday()
    if weekly_count + days_left < 4:
         reasons.append("weekly_count_impossible")

    is_compliant = len(reasons) == 0
    
    return {
        "is_compliant": is_compliant,
        "reasons": reasons,
        "consecutive_misses": max_consecutive,
        "weekly_count": weekly_count
    }
