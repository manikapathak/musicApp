from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.config import settings
from app.database import Base, engine
from app.models import Favorite, Song, User
from app.routes import auth, song

del Favorite, Song, User

settings.media_root.mkdir(parents=True, exist_ok=True)
Base.metadata.create_all(engine)

app = FastAPI(title="Spotify Clone API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.mount("/media", StaticFiles(directory=settings.media_root), name="media")

app.include_router(auth.router, prefix="/auth", tags=["auth"])
app.include_router(song.router, prefix="/song", tags=["song"])


@app.get("/")
def health_check() -> dict:
    return {"status": "ok"}
