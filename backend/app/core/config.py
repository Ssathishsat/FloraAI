from functools import lru_cache
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env", env_file_encoding="utf-8",
        case_sensitive=False, extra="ignore",
    )
    app_name: str = "FloraAI"
    app_version: str = "1.0.0"
    debug: bool = False
    allowed_origins: list[str] = ["*"]

    # Database – default SQLite for local dev; set DATABASE_URL in .env for PostgreSQL
    database_url: str = "sqlite+aiosqlite:///./floraai_dev.db"

    secret_key: str = "CHANGE_ME_IN_PRODUCTION_32_CHARS_MIN"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60
    refresh_token_expire_days: int = 30

    plantnet_api_key: str = ""
    plantnet_api_url: str = "https://my-api.plantnet.org/v2/identify/all"

    # LLM – Gemini (primary) / OpenAI (optional fallback)
    gemini_api_key: str = ""
    gemini_model: str = "gemini-3.5-flash-lite"
    gemini_embedding_model: str = "models/gemini-embedding-001"

    openai_api_key: str = ""
    openai_model: str = "gpt-4o-mini"
    openai_max_tokens: int = 1024

    chroma_persist_dir: str = "./chroma_db"
    knowledge_base_dir: str = "../knowledge_base"  # relative to backend/
    rag_top_k: int = 5
    min_confidence_threshold: float = 0.35

    max_image_size_mb: int = 10
    allowed_image_types: list[str] = ["image/jpeg", "image/png", "image/webp"]
    rate_limit_per_minute: int = 60


@lru_cache
def get_settings() -> Settings:
    return Settings()
