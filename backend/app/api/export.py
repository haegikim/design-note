import csv
import io
from typing import Annotated

from fastapi import APIRouter, Depends
from fastapi.responses import Response
from sqlalchemy.orm import Session

from ..db.session import get_db
from ..models.domain import JournalEntry, User
from .auth import _get_current_user

router = APIRouter(prefix="/export", tags=["export"])


@router.get("/csv")
async def export_csv(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(_get_current_user)],
):
    entries = (
        db.query(JournalEntry)
        .filter(JournalEntry.user_id == current_user.id)
        .order_by(JournalEntry.entry_date.asc())
        .all()
    )

    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(
        [
            "id",
            "entry_date",
            "good_text",
            "bad_text",
            "proposed_change_text",
            "venue_name",
            "lat",
            "lng",
            "status",
            "created_at",
        ]
    )
    for entry in entries:
        writer.writerow(
            [
                entry.id,
                entry.entry_date.isoformat() if entry.entry_date else "",
                entry.good_text or "",
                entry.bad_text or "",
                entry.proposed_change_text or "",
                entry.venue_name or "",
                entry.lat if entry.lat is not None else "",
                entry.lng if entry.lng is not None else "",
                entry.status or "",
                entry.created_at.isoformat() if entry.created_at else "",
            ]
        )

    return Response(
        content=output.getvalue(),
        media_type="text/csv",
        headers={"Content-Disposition": 'attachment; filename="journal_export.csv"'},
    )

