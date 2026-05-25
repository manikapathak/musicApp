# Spotify Clone Backend

FastAPI backend for the rebuilt Flutter Spotify clone. It preserves the tutorial API used by the Flutter client and runs locally without PostgreSQL or Cloudinary by default.

## Setup

```bash
cd server
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8001
```

The default database is SQLite at `server/spotify_clone.db`. Uploaded audio and thumbnail files are stored under `server/media/` and served from `/media`.

## Configuration

Environment variables:

- `DATABASE_URL`: SQLAlchemy database URL. Default: `sqlite:///./spotify_clone.db`.
- `JWT_SECRET`: secret used to sign auth tokens. Default matches the tutorial: `password_key`.
- `MEDIA_ROOT`: upload storage directory. Default: `media`.

If you run the Flutter app on a physical Android device, use your PC LAN IP instead of `10.0.2.2`.
For example:

```bash
flutter run -d <device-id> --dart-define=ANDROID_SERVER_HOST=192.168.1.6
```

## Endpoints

- `POST /auth/signup`
- `POST /auth/login`
- `GET /auth/`
- `POST /song/upload`
- `GET /song/list`
- `POST /song/favorite`
- `GET /song/list/favorites`

Authenticated endpoints require an `x-auth-token` header.
