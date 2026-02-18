import os
import uuid
from pathlib import Path


class StorageService:
    def create_presigned_upload(self, filename: str, content_type: str) -> dict:
        raise NotImplementedError

    def finalize_upload(self, storage_key: str) -> dict:
        raise NotImplementedError


class LocalStorageService(StorageService):
    def __init__(self):
        self.upload_base = os.getenv("UPLOAD_BASE_URL", "http://localhost:8000/mock-storage")
        self.public_base = os.getenv("PUBLIC_FILE_BASE_URL", "http://localhost:8000/files")

    def create_presigned_upload(self, filename: str, content_type: str) -> dict:
        extension = Path(filename).suffix or ""
        storage_key = f"uploads/{uuid.uuid4().hex}{extension}"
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


async def get_storage_service() -> StorageService:
    return LocalStorageService()
