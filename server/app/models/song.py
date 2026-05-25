from sqlalchemy import String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class Song(Base):
    __tablename__ = "songs"

    id: Mapped[str] = mapped_column(String, primary_key=True)
    song_url: Mapped[str] = mapped_column(Text)
    thumbnail_url: Mapped[str] = mapped_column(Text)
    artist: Mapped[str] = mapped_column(Text)
    song_name: Mapped[str] = mapped_column(String(100))
    hex_code: Mapped[str] = mapped_column(String(6))
