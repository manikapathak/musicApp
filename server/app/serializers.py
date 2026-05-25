from app.models.favorite import Favorite
from app.models.song import Song
from app.models.user import User


def favorite_to_dict(favorite: Favorite) -> dict:
    return {
        "id": favorite.id,
        "song_id": favorite.song_id,
        "user_id": favorite.user_id,
    }


def song_to_dict(song: Song) -> dict:
    return {
        "id": song.id,
        "song_name": song.song_name,
        "artist": song.artist,
        "thumbnail_url": song.thumbnail_url,
        "song_url": song.song_url,
        "hex_code": song.hex_code,
    }


def user_to_dict(user: User) -> dict:
    return {
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "favorites": [favorite_to_dict(favorite) for favorite in user.favorites],
    }


def favorite_with_song_to_dict(favorite: Favorite) -> dict:
    data = favorite_to_dict(favorite)
    data["song"] = song_to_dict(favorite.song)
    return data
