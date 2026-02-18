from typing import Annotated, Dict

from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel

from .auth import _get_current_user
from ..models.domain import User
from ..services.storage import StorageService, get_storage_service

router = APIRouter(prefix="/uploads", tags=["uploads"])


class PresignRequest(BaseModel):
    filename: str
    content_type: str


class PresignResponse(BaseModel):
    storage_key: str
    upload_url: str
    method: str
    headers: Dict[str, str]


class FinalizeRequest(BaseModel):
    storage_key: str


class FinalizeResponse(BaseModel):
    storage_key: str
    file_url: str


@router.post("/presign", response_model=PresignResponse)
async def presign_upload(
    payload: PresignRequest,
    current_user: Annotated[User, Depends(_get_current_user)],
    storage: Annotated[StorageService, Depends(get_storage_service)],
):
    _ = current_user
    return storage.create_presigned_upload(current_user.id, payload.filename, payload.content_type)


@router.post("/finalize", response_model=FinalizeResponse)
async def finalize_upload(
    payload: FinalizeRequest,
    current_user: Annotated[User, Depends(_get_current_user)],
    storage: Annotated[StorageService, Depends(get_storage_service)],
):
    _ = current_user
    owner_user_id = storage.extract_user_id_from_storage_key(payload.storage_key)
    if owner_user_id is None:
        raise HTTPException(status_code=400, detail="Invalid storage key")
    if owner_user_id != current_user.id:
        raise HTTPException(status_code=403, detail="Forbidden")
    return storage.finalize_upload(payload.storage_key)
