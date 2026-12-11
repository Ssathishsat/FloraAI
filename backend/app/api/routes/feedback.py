import uuid
from datetime import datetime, timezone
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from app.core.dependencies import get_current_user_id
from app.database.base import get_db
from app.models.db_models import UserFeedback
from app.schemas.schemas import FeedbackOut, FeedbackRequest

router = APIRouter(prefix="/feedback", tags=["Feedback"])


@router.post("", response_model=FeedbackOut, status_code=201)
async def submit_feedback(payload: FeedbackRequest,
                          user_id: str = Depends(get_current_user_id),
                          db: AsyncSession = Depends(get_db)):
    fb = UserFeedback(id=str(uuid.uuid4()), user_id=user_id,
                      scan_id=payload.scan_id, rating=payload.rating,
                      comment=payload.comment, created_at=datetime.now(timezone.utc))
    db.add(fb)
    await db.flush()
    return FeedbackOut.model_validate(fb)
