"""
Kimlik doğrulama yardımcıları.
Şifre hash'leme (sha256_crypt) ve JWT token işlemleri.
"""

from datetime import datetime, timedelta, timezone
import os
from typing import Optional

from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
import jwt as pyjwt
from passlib.context import CryptContext
from sqlalchemy.orm import Session

from database import get_db
from models import User
from schemas import TokenData

# ─── Yapılandırma ────────────────────────────────────────────────

SECRET_KEY = os.environ.get("JWT_SECRET_KEY", "")
if len(SECRET_KEY.strip().encode("utf-8")) < 32:
    raise RuntimeError("JWT_SECRET_KEY must contain at least 32 UTF-8 bytes.")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 30

# ─── Şifre İşlemleri ────────────────────────────────────────────

pwd_context = CryptContext(schemes=["sha256_crypt"], deprecated="auto")


def hash_password(password: str) -> str:
    """Şifreyi hash'le."""
    return pwd_context.hash(password)


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Düz metin şifreyi hash ile karşılaştır."""
    return pwd_context.verify(plain_password, hashed_password)


# ─── JWT Token İşlemleri ─────────────────────────────────────────

def create_access_token(data: dict, expires_delta: Optional[timedelta] = None) -> str:
    """
    JWT erişim token'ı oluştur.
    Varsayılan süre: 30 dakika.
    """
    to_encode = data.copy()
    
    # İŞTE ÇÖZÜM BURADA: Veritabanından gelen tam sayı ID'yi metne (string) çeviriyoruz
    if "sub" in to_encode:
        to_encode["sub"] = str(to_encode["sub"])
        
    expire = datetime.now(timezone.utc) + (expires_delta or timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES))
    to_encode.update({"exp": expire})
    return pyjwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

# ─── JWT Token İşlemleri (GÜNCELLENDİ) ───────────────────────────

def decode_access_token(token: str) -> Optional[TokenData]:
    """JWT token'ı çöz ve kullanıcı ID'sini döndür. Hata varsa terminale yazdır."""
    try:
        payload = pyjwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        
        # Sadece "sub" değil, "user_id" veya "id" kullanılmış olma ihtimaline karşı güvenli arama
        user_id = payload.get("sub") or payload.get("user_id") or payload.get("id")
        
        if user_id is None:
            print(f"🚨 TOKEN HATASI: Biletin içinde kullanıcı ID'si bulunamadı! İçerik: {payload}")
            return None
            
        # ID'yi garantiye almak için tam sayıya çeviriyoruz
        return TokenData(user_id=int(user_id))
        
    except pyjwt.ExpiredSignatureError:
        print("🚨 TOKEN HATASI: Biletin süresi dolmuş! Yeniden giriş yapılmalı.")
        return None
    except pyjwt.PyJWTError as e:
        print(f"🚨 TOKEN HATASI: Geçersiz veya bozuk bilet! Detay: {e}")
        return None
    except Exception as e:
        print(f"🚨 BEKLENMEYEN TOKEN HATASI: {e}")
        return None

# ─── FastAPI Dependency (GÜNCELLENDİ) ────────────────────────────

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")

def get_current_user(
    token: str = Depends(oauth2_scheme),
    db: Session = Depends(get_db)
) -> User:
    """Mevcut kullanıcıyı JWT token'dan çöz."""
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Geçersiz kimlik bilgileri",
        headers={"WWW-Authenticate": "Bearer"},
    )

    token_data = decode_access_token(token)
    if token_data is None or token_data.user_id is None:
        raise credentials_exception

    user = db.query(User).filter(User.id == token_data.user_id).first()
    if user is None:
        print(f"🚨 KULLANICI BULUNAMADI: Veritabanında ID'si {token_data.user_id} olan kullanıcı yok.")
        raise credentials_exception

    return user
