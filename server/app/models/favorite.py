from sqlalchemy import ForeignKey, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


class Favorite(Base):
    __tablename__ = "favorites"
    __table_args__ = (UniqueConstraint("song_id", "user_id", name="uq_song_user"),)

    id: Mapped[str] = mapped_column(String, primary_key=True)
    song_id: Mapped[str] = mapped_column(String, ForeignKey("songs.id"))
    user_id: Mapped[str] = mapped_column(String, ForeignKey("users.id"))

    song = relationship("Song")
    user = relationship("User", back_populates="favorites")
