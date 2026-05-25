# Spotify Clone

A full-stack rebuild of Rivaan Ranawat's Spotify clone tutorial project. It includes a Flutter client and a FastAPI backend while preserving the original feature set: authentication, persistent session tokens, song listing, favorites, local recently played songs, song upload, audio preview, full player view, mini player, animated gradients, and REST integration.

## Setup

1. Install the latest stable Flutter SDK and Python 3.11+.
2. Start the backend API:

```bash
cd server
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

3. In another terminal, run the Flutter app from the project root:

```bash
flutter pub get
flutter run
```

Android emulators use `http://10.0.2.2:8000`. Other platforms use `http://127.0.0.1:8000`. To point at another backend, edit `lib/core/constants/server_constant.dart`.

## Dependencies

- `flutter_riverpod` for state management.
- `http` and `fpdart` for API repositories and typed success/failure results.
- `shared_preferences` for the auth token.
- `hive` and `hive_flutter` for recently played songs.
- `file_picker`, `dotted_border`, `flex_color_picker`, and `audio_waveforms` for song upload.
- `just_audio` and `just_audio_background` for playback and media metadata.
- Backend: FastAPI, Uvicorn, SQLAlchemy, Pydantic, bcrypt, PyJWT, and python-multipart.

## Project Structure

```text
lib/
  core/
    constants/      API host configuration
    failure/        App failure model
    models/         Shared user model
    providers/      Current user and current song state
    theme/          Dark Spotify-style theme and palette
    widgets/        Shared form and loading widgets
    utils.dart      File picking, color helpers, snack bars
  features/
    auth/           Auth pages, repositories, and view model
    home/           Song models, repositories, pages, player widgets
assets/images/      Navigation and player icons
test/               Widget smoke test
android/ ios/ web/ windows/ linux/ macos/
                    Flutter platform runners
server/
  app/
    models/         SQLAlchemy models
    routes/         Auth and song API routes
    schemas/        Pydantic request schemas
    middleware/     JWT auth dependency
  media/            Local upload storage
  requirements.txt  Backend dependencies
```

## API Contract

The included backend provides these routes:

- `POST /auth/signup`
- `POST /auth/login`
- `GET /auth/`
- `POST /song/upload`
- `GET /song/list`
- `POST /song/favorite`
- `GET /song/list/favorites`

Authenticated requests send the token in the `x-auth-token` header.
