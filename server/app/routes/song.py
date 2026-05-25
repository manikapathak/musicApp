import shutil
import uuid
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, HTTPException, Request, UploadFile
from sqlalchemy.orm import Session, joinedload

from app.config import settings
from app.database import get_db
from app.middleware.auth_middleware import auth_middleware
from app.models.favorite import Favorite
from app.models.song import Song
from app.schemas.song import FavoriteSong
from app.serializers import favorite_with_song_to_dict, song_to_dict

router = APIRouter()


@router.post("/upload", status_code=201)
def upload_song(
    request: Request,
    song: UploadFile = File(...),
    thumbnail: UploadFile = File(...),
    artist: str = Form(...),
    song_name: str = Form(...),
    hex_code: str = Form(...),
    db: Session = Depends(get_db),
    auth_dict: dict = Depends(auth_middleware),
) -> dict:
    del auth_dict
    song_id = str(uuid.uuid4())
    song_dir = settings.media_root / "songs" / song_id
    song_dir.mkdir(parents=True, exist_ok=True)

    song_path = _save_upload(song, song_dir, "song")
    thumbnail_path = _save_upload(thumbnail, song_dir, "thumbnail")

    new_song = Song(
        id=song_id,
        song_name=song_name,
        artist=artist,
        hex_code=hex_code.replace("#", "")[:6],
        song_url=_media_url(request, song_path),
        thumbnail_url=_media_url(request, thumbnail_path),
    )

    db.add(new_song)
    db.commit()
    db.refresh(new_song)
    return song_to_dict(new_song)


@router.get("/list")
def list_songs(
    db: Session = Depends(get_db),
    auth_details: dict = Depends(auth_middleware),
) -> list[dict]:
    del auth_details
    songs = db.query(Song).all()
    return [song_to_dict(song) for song in songs]


@router.post("/favorite")
def favorite_song(
    song: FavoriteSong,
    db: Session = Depends(get_db),
    auth_details: dict = Depends(auth_middleware),
) -> dict:
    user_id = auth_details["uid"]
    existing_song = db.query(Song).filter(Song.id == song.song_id).first()
    if not existing_song:
        raise HTTPException(404, "Song not found!")

    fav_song = db.query(Favorite).filter(
        Favorite.song_id == song.song_id,
        Favorite.user_id == user_id,
    ).first()

    if fav_song:
        db.delete(fav_song)
        db.commit()
        return {"message": False}

    new_fav = Favorite(id=str(uuid.uuid4()), song_id=song.song_id, user_id=user_id)
    db.add(new_fav)
    db.commit()
    return {"message": True}


@router.get("/list/favorites")
def list_fav_songs(
    db: Session = Depends(get_db),
    auth_details: dict = Depends(auth_middleware),
) -> list[dict]:
    user_id = auth_details["uid"]
    fav_songs = db.query(Favorite).filter(Favorite.user_id == user_id).options(
        joinedload(Favorite.song),
    ).all()
    return [favorite_with_song_to_dict(fav_song) for fav_song in fav_songs]


def _save_upload(upload: UploadFile, directory: Path, prefix: str) -> Path:
    suffix = Path(upload.filename or "").suffix
    filename = f"{prefix}{suffix}"
    destination = directory / filename

    with destination.open("wb") as buffer:
        shutil.copyfileobj(upload.file, buffer)

    return destination


def _media_url(request: Request, path: Path) -> str:
    relative_path = path.relative_to(settings.media_root).as_posix()
    return str(request.url_for("media", path=relative_path))
