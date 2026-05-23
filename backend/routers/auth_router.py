"""
Kimlik doğrulama endpoint'leri.
Kayıt ol ve giriş yap işlemleri.
"""

import json
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from database import get_db
from models import User
from schemas import UserCreate, UserLogin, Token
from auth import hash_password, verify_password, create_access_token

router = APIRouter(prefix="/auth", tags=["Kimlik Doğrulama"])


@router.post("/register", response_model=Token, status_code=status.HTTP_201_CREATED)
def register(user_data: UserCreate, db: Session = Depends(get_db)):
    """
    Yeni kullanıcı kaydı oluştur.
    Başarılı kayıt sonrası JWT token döndürür.
    """
    # E-posta zaten var mı kontrol et
    existing = db.query(User).filter(User.email == user_data.email).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Bu e-posta adresi zaten kayıtlı"
        )

    # Yeni kullanıcı oluştur
    new_user = User(
        email=user_data.email,
        password_hash=hash_password(user_data.password),
        phone=user_data.phone,
        allergies="[]",
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    # Token oluştur ve döndür
    token = create_access_token(data={"sub": new_user.id})
    return Token(access_token=token)


@router.post("/login", response_model=Token)
def login(user_data: UserLogin, db: Session = Depends(get_db)):
    """
    Kullanıcı girişi.
    E-posta ve şifre doğrulaması sonrası JWT token döndürür.
    """
    user = db.query(User).filter(User.email == user_data.email).first()

    if not user or not verify_password(user_data.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="E-posta veya şifre hatalı",
            headers={"WWW-Authenticate": "Bearer"},
        )

    token = create_access_token(data={"sub": user.id})
    return Token(access_token=token)
