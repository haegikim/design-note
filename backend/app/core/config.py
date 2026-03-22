import os
from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    PROJECT_NAME: str = "Design Note"
    API_V1_STR: str = "/api/v1"
    SECRET_KEY: str | None = os.getenv("JWT_SECRET_KEY")
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24
    DATABASE_URL: str = os.getenv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/design_note")

    class Config:
        case_sensitive = True

settings = Settings()

if not settings.SECRET_KEY:
    raise RuntimeError("JWT_SECRET_KEY environment variable is not set")
