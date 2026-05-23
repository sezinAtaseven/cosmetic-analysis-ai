"""
Bileşen analiz endpoint'i.
OCR metnini alır, analiz eder, sonuçları döndürür ve geçmişe kaydeder.
"""

import json
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from database import get_db
from models import User, ScanHistory
from schemas import AnalysisRequest, AnalysisResponse
from auth import get_current_user
from analysis_engine import calculate_analysis

router = APIRouter(tags=["Analiz"])


@router.post("/analyze", response_model=AnalysisResponse)
def analyze_ingredients(
    request: AnalysisRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """
    OCR metnini analiz et.

    1. Kullanıcının cilt tipi ve alerjenlerini al
    2. Analiz motorunu çalıştır
    3. Sonucu geçmişe kaydet
    4. Analiz sonucunu döndür
    """
    # Kullanıcı alerjenlerini çöz
    allergies = []
    try:
        allergies = json.loads(current_user.allergies or "[]")
    except (json.JSONDecodeError, TypeError):
        allergies = []

    # Analizi çalıştır
    result = calculate_analysis(
        raw_text=request.scanned_text,
        skin_type=current_user.skin_type,
        allergies=allergies,
        product_category=request.product_category,
        product_name=request.product_name,
    )

    # Geçmişe kaydet
    history_entry = ScanHistory(
        user_id=current_user.id,
        scanned_text=request.scanned_text,
        analysis_result=result.json(),
        product_name=request.product_name,
        overall_score=str(result.overall_score),
    )
    db.add(history_entry)
    db.commit()

    return result
