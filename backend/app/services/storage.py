import os
import re
import uuid
from pathlib import Path


class StorageService:
    def create_presigned_upload(self, user_id: int, filename: str, content_type: str) -> dict:
        raise NotImplementedError

    def finalize_upload(self, storage_key: str) -> dict:
        raise NotImplementedError


class LocalStorageService(StorageService):
    _key_pattern = re.compile(r"^uploads/u_(\d+)/([a-f0-9]{32})(\.[A-Za-z0-9]+)?$")

    def __init__(self):
        self.upload_base = os.getenv("UPLOAD_BASE_URL", "http://localhost:8000/mock-storage")
        self.public_base = os.getenv("PUBLIC_FILE_BASE_URL", "http://localhost:8000/files")

    def create_presigned_upload(self, user_id: int, filename: str, content_type: str) -> dict:
        extension = Path(filename).suffix or ""
        storage_key = f"uploads/u_{user_id}/{uuid.uuid4().hex}{extension}"
        upload_url = f"{self.upload_base}/{storage_key}"
        return {
            "storage_key": storage_key,
            "upload_url": upload_url,
            "method": "PUT",
            "headers": {"Content-Type": content_type},
        }

    def finalize_upload(self, storage_key: str) -> dict:
        file_url = f"{self.public_base}/{storage_key}"
        return {
            "storage_key": storage_key,
            "file_url": file_url,
        }

    def extract_user_id_from_storage_key(self, storage_key: str) -> int | None:
        if ".." in storage_key:
            return None
        match = self._key_pattern.fullmatch(storage_key)
        if not match:
            return None
        return int(match.group(1))


async def get_storage_service() -> StorageService:
    return LocalStorageService()
