import os
from pathlib import Path

from dotenv import load_dotenv


load_dotenv()


class Settings:
    database_url: str = os.getenv("DATABASE_URL", "sqlite:///./spotify_clone.db")
    jwt_secret: str = os.getenv("JWT_SECRET", "password_key")
    media_root: Path = Path(os.getenv("MEDIA_ROOT", "media"))


settings = Settings()
