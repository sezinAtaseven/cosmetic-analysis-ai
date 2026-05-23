"""
SQLAlchemy ORM modelleri.
Kullanıcı verileri ve tarama geçmişi tablolarını tanımlar.
"""

from datetime import datetime, timezone
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey, Text
from sqlalchemy.orm import relationship

from database import Base


class User(Base):
    """Kullanıcı tablosu — kimlik doğrulama ve profil bilgileri."""
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    email = Column(String(255), unique=True, index=True, nullable=False)
    password_hash = Column(String(255), nullable=False)
    phone = Column(String(20), nullable=True)
    skin_type = Column(String(20), nullable=True)       # dry, oily, combination, sensitive
    allergies = Column(Text, nullable=True, default="[]")  # JSON string: ["paraben", "fragrance"]
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))

    # İlişkiler
    scan_history = relationship("ScanHistory", back_populates="user", cascade="all, delete-orphan")

    def __repr__(self):
        return f"<User(id={self.id}, email={self.email})>"


class ScanHistory(Base):
    """Tarama geçmişi tablosu — kullanıcının taradığı ürünleri saklar."""
    __tablename__ = "scan_history"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    scanned_text = Column(Text, nullable=False)             # OCR'dan gelen ham metin
    analysis_result = Column(Text, nullable=False)          # JSON string — analiz sonucu
    product_name = Column(String(255), nullable=True)       # Opsiyonel ürün adı
    overall_score = Column(String(10), nullable=True)       # Hızlı filtreleme için
    timestamp = Column(DateTime, default=lambda: datetime.now(timezone.utc))

    # İlişkiler
    user = relationship("User", back_populates="scan_history")

    def __repr__(self):
        return f"<ScanHistory(id={self.id}, user_id={self.user_id}, score={self.overall_score})>"
