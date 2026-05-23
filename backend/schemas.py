"""
Pydantic şemaları — API istek/yanıt doğrulama.
Pydantic v1 uyumlu.
"""

from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, Field


# ─── Auth Şemaları ───────────────────────────────────────────────

class UserCreate(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)
    password: str = Field(..., min_length=6, max_length=128)
    phone: Optional[str] = Field(None, max_length=20)


class UserLogin(BaseModel):
    email: str
    password: str


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"


class TokenData(BaseModel):
    user_id: Optional[int] = None


# ─── Profil Şemaları ─────────────────────────────────────────────

class ProfileUpdate(BaseModel):
    skin_type: Optional[str] = None
    allergies: Optional[List[str]] = None
    phone: Optional[str] = None


class ProfileResponse(BaseModel):
    id: int
    email: str
    phone: Optional[str] = None
    skin_type: Optional[str] = None
    allergies: List[str] = []
    created_at: Optional[datetime] = None

    class Config:
        orm_mode = True


# ─── Analiz Şemaları ─────────────────────────────────────────────

class AnalysisRequest(BaseModel):
    scanned_text: str = Field(..., min_length=3, max_length=5000)
    product_category: Optional[str] = None
    product_name: Optional[str] = None


class IngredientDetail(BaseModel):
    inci_name: str
    score: float
    categories: List[str] = []
    allergen: bool = False
    irritant_level: str = "low"
    vegan: bool = True
    organic: bool = False
    description: str = ""
    is_flagged: bool = False
    flag_reason: Optional[str] = None


class AlternativeProduct(BaseModel):
    name: str
    brand: str
    category: str
    score: float
    ingredient_count: int
    key_ingredients: List[str] = []


class AnalysisResponse(BaseModel):
    ingredients: List[IngredientDetail]
    overall_score: float
    organic_ratio: float
    synthetic_ratio: float
    vegan: bool
    allergen_warnings: List[str] = []
    unknown_ingredients: List[str] = []
    alternatives: List[AlternativeProduct] = []
    summary: str = ""


# ─── Geçmiş Şemaları ─────────────────────────────────────────────

class ScanHistoryItem(BaseModel):
    id: int
    scanned_text: str
    overall_score: Optional[str] = None
    product_name: Optional[str] = None
    timestamp: Optional[datetime] = None

    class Config:
        orm_mode = True


class ScanHistoryResponse(BaseModel):
    items: List[ScanHistoryItem]
    total: int
