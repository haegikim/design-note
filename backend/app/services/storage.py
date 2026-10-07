import os
import re
import uuid
from pathlib import Path
import boto3
from botocore.client import Config
from botocore.exceptions import ClientError


class StorageService:
    def __init__(self):
        self.s3 = boto3.client(
            "s3",
            endpoint_url=os.getenv("MINIO_ENDPOINT_URL", "http://minio:9000"),
            aws_access_key_id=os.getenv("MINIO_ACCESS_KEY", "admin"),
            aws_secret_access_key=os.getenv("MINIO_SECRET_KEY", "password"),
            config=Config(signature_version="s3v4"),
            region_name="us-east-1",
        )
        self.bucket_name = os.getenv("MINIO_BUCKET_NAME", "design-note")
        self._key_pattern = re.compile(r"^uploads/u_(\d+)/([a-f0-9]{32})(\.[A-Za-z0-9]+)?$")

    def create_presigned_upload(self, user_id: int, filename: str, content_type: str) -> dict:
        extension = Path(filename).suffix or ""
        storage_key = f"uploads/u_{user_id}/{uuid.uuid4().hex}{extension}"
        
        try:
            upload_url = self.s3.generate_presigned_url(
                "put_object",
                Params={
                    "Bucket": self.bucket_name,
                    "Key": storage_key,
                    "ContentType": content_type,
                },
                ExpiresIn=3600,
            )
        except ClientError:
            raise Exception("Could not generate presigned upload URL")

        return {
            "storage_key": storage_key,
            "upload_url": upload_url,
            "method": "PUT",
            "headers": {"Content-Type": content_type},
        }

    def finalize_upload(self, storage_key: str) -> dict:
        file_url = self.generate_presigned_get_url(storage_key)
        return {
            "storage_key": storage_key,
            "file_url": file_url,
        }

    def generate_presigned_get_url(self, storage_key: str, expiration: int = 3600) -> str:
        try:
            response = self.s3.generate_presigned_url(
                "get_object",
                Params={"Bucket": self.bucket_name, "Key": storage_key},
                ExpiresIn=expiration,
            )
        except ClientError:
            raise Exception("Could not generate presigned GET URL")
        return response

    def upload_bytes(self, data: bytes, storage_key: str, content_type: str = "image/png") -> str:
        try:
            self.s3.put_object(
                Bucket=self.bucket_name,
                Key=storage_key,
                Body=data,
                ContentType=content_type,
            )
            return self.generate_presigned_get_url(storage_key)
        except Exception:
            return ""

    def extract_user_id_from_storage_key(self, storage_key: str) -> int | None:
        if ".." in storage_key:
            return None
        match = self._key_pattern.fullmatch(storage_key)
        if not match:
            return None
        return int(match.group(1))


async def get_storage_service() -> StorageService:
    return StorageService()
