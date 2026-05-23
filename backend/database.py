"""
Veritabanı bağlantı ve oturum yönetimi.
SQLite kullanarak sıfır kurulum ile çalışır.
"""

from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker, DeclarativeBase

# SQLite veritabanı dosyası proje kök dizininde oluşturulur
SQLALCHEMY_DATABASE_URL = "sqlite:///./kozmetik.db"

engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False}  # SQLite için gerekli
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


class Base(DeclarativeBase):
    """Tüm DB modellerinin miras alacağı temel sınıf."""
    pass


def get_db():
    """
    FastAPI dependency injection için veritabanı oturumu sağlar.
    Her istek sonrasında oturum otomatik kapatılır.
    """
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
