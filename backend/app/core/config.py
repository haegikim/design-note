import os
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    PROJECT_NAME: str = "Design Note"
    API_V1_STR: str = "/api/v1"
    SECRET_KEY: str | None = os.getenv("JWT_SECRET_KEY")
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24
    DATABASE_URL: str = os.getenv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/design_note")
    AI_REMIX_ENABLED: bool = os.getenv("AI_REMIX_ENABLED", "true").lower() in ("true", "1", "t")
    REMIX_BASE_URL: str = os.getenv("REMIX_BASE_URL", "http://127.0.0.1:10531/v1")
    REMIX_API_KEY: str = os.getenv("REMIX_API_KEY", "dummy-key")
    REMIX_IMAGE_MODEL: str = os.getenv("REMIX_IMAGE_MODEL", "gpt-image-2")
    REMIX_ANALYSIS_MODEL: str = os.getenv("REMIX_ANALYSIS_MODEL", "gpt-5.6-terra")
    REMIX_DAILY_LIMIT_PER_USER: int = int(os.getenv("REMIX_DAILY_LIMIT_PER_USER", "5"))
    REMIX_TIMEOUT_SECONDS: int = int(os.getenv("REMIX_TIMEOUT_SECONDS", "90"))

    class Config:
        case_sensitive = True

settings = Settings()

if not settings.SECRET_KEY:
    raise RuntimeError("JWT_SECRET_KEY environment variable is not set")
