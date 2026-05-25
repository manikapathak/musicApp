import uuid

import bcrypt
from fastapi import APIRouter, Depends, HTTPException
import jwt
from sqlalchemy.orm import Session, joinedload

from app.config import settings
from app.database import get_db
from app.middleware.auth_middleware import auth_middleware
from app.models.user import User
from app.schemas.auth import UserCreate, UserLogin
from app.serializers import user_to_dict

router = APIRouter()


@router.post("/signup", status_code=201)
def signup_user(user: UserCreate, db: Session = Depends(get_db)) -> dict:
    user_db = db.query(User).filter(User.email == user.email).first()
    if user_db:
        raise HTTPException(400, "User with the same email already exists!")

    hashed_pw = bcrypt.hashpw(user.password.encode(), bcrypt.gensalt())
    user_db = User(
        id=str(uuid.uuid4()),
        email=str(user.email),
        password=hashed_pw,
        name=user.name,
    )

    db.add(user_db)
    db.commit()
    db.refresh(user_db)
    return user_to_dict(user_db)


@router.post("/login")
def login_user(user: UserLogin, db: Session = Depends(get_db)) -> dict:
    user_db = db.query(User).filter(User.email == user.email).options(
        joinedload(User.favorites)
    ).first()
    if not user_db:
        raise HTTPException(400, "User with this email does not exist!")

    is_match = bcrypt.checkpw(user.password.encode(), user_db.password)
    if not is_match:
        raise HTTPException(400, "Incorrect password!")

    token = jwt.encode({"id": user_db.id}, settings.jwt_secret, algorithm="HS256")
    return {"token": token, "user": user_to_dict(user_db)}


@router.get("/")
def current_user_data(
    db: Session = Depends(get_db),
    user_dict: dict = Depends(auth_middleware),
) -> dict:
    user = db.query(User).filter(User.id == user_dict["uid"]).options(
        joinedload(User.favorites)
    ).first()

    if not user:
        raise HTTPException(404, "User not found!")

    return user_to_dict(user)
