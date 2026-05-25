from fastapi import Header, HTTPException
import jwt

from app.config import settings


def auth_middleware(x_auth_token: str | None = Header(default=None)) -> dict:
    if not x_auth_token:
        raise HTTPException(401, "No auth token, access denied!")

    try:
        verified_token = jwt.decode(
            x_auth_token,
            settings.jwt_secret,
            algorithms=["HS256"],
        )
    except jwt.PyJWTError as exc:
        raise HTTPException(
            401,
            "Token is not valid, authorization failed.",
        ) from exc

    uid = verified_token.get("id")
    if not uid:
        raise HTTPException(
            401,
            "Token verification failed, authorization denied!",
        )

    return {"uid": uid, "token": x_auth_token}
