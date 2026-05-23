"""
Kullanıcı profil endpoint'leri.
Profil görüntüleme, güncelleme ve tarama geçmişi.
"""

import json
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from database import get_db
from models import User, ScanHistory
from schemas import ProfileUpdate, ProfileResponse, ScanHistoryItem, ScanHistoryResponse
from auth import get_current_user

router = APIRouter(prefix="/profile", tags=["Profil"])


@router.get("/", response_model=ProfileResponse)
def get_profile(current_user: User = Depends(get_current_user)):
    """Mevcut kullanıcının profil bilgilerini getir."""
    allergies = []
    try:
        allergies = json.loads(current_user.allergies or "[]")
    except (json.JSONDecodeError, TypeError):
        allergies = []

    return ProfileResponse(
        id=current_user.id,
        email=current_user.email,
        phone=current_user.phone,
        skin_type=current_user.skin_type,
        allergies=allergies,
        created_at=current_user.created_at,
    )


@router.put("/", response_model=ProfileResponse)
def update_profile(
    profile_data: ProfileUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    Kullanıcı profilini güncelle.
    Cilt tipi, alerjenler ve telefon numarası güncellenebilir.
    """
    if profile_data.skin_type is not None:
        current_user.skin_type = profile_data.skin_type

    if profile_data.allergies is not None:
        current_user.allergies = json.dumps(profile_data.allergies)

    if profile_data.phone is not None:
        current_user.phone = profile_data.phone

    db.commit()
    db.refresh(current_user)

    allergies = []
    try:
        allergies = json.loads(current_user.allergies or "[]")
    except (json.JSONDecodeError, TypeError):
        allergies = []

    return ProfileResponse(
        id=current_user.id,
        email=current_user.email,
        phone=current_user.phone,
        skin_type=current_user.skin_type,
        allergies=allergies,
        created_at=current_user.created_at,
    )


@router.get("/history", response_model=ScanHistoryResponse)
def get_scan_history(
    limit: int = 20,
    offset: int = 0,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Kullanıcının tarama geçmişini getir."""
    total = db.query(ScanHistory).filter(
        ScanHistory.user_id == current_user.id
    ).count()

    items = db.query(ScanHistory).filter(
        ScanHistory.user_id == current_user.id
    ).order_by(
        ScanHistory.timestamp.desc()
    ).offset(offset).limit(limit).all()

    return ScanHistoryResponse(
        items=[ScanHistoryItem.from_orm(item) for item in items],
        total=total,
    )
