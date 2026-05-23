"""
INCI Bileşen Analiz Motoru.
OCR metnini parse eder, ingredients.json'da arar,
kullanıcı profiline göre kişiselleştirilmiş puanlama yapar.
"""

import json
import os
import re
from difflib import get_close_matches
from typing import Optional

from schemas import IngredientDetail, AlternativeProduct, AnalysisResponse

# ─── Veri Yükleme ────────────────────────────────────────────────

DATA_DIR = os.path.join(os.path.dirname(__file__), "data")


def _load_json(filename: str) -> list[dict]:
    """JSON veri dosyasını yükle."""
    filepath = os.path.join(DATA_DIR, filename)
    with open(filepath, "r", encoding="utf-8") as f:
        return json.load(f)


# Uygulama başlangıcında bir kez yükle
_ingredients_db: list[dict] = []
_products_db: list[dict] = []
_inci_names_map: dict[str, dict] = {}


def initialize_data():
    """Veri dosyalarını belleğe yükle ve indeksle."""
    global _ingredients_db, _products_db, _inci_names_map

    _ingredients_db = _load_json("ingredients.json")
    _products_db = _load_json("products.json")

    # Hızlı arama için INCI isimlerini normalize edip indeksle
    _inci_names_map = {}
    for item in _ingredients_db:
        normalized = normalize_inci_name(item["inci_name"])
        _inci_names_map[normalized] = item


# ─── Metin İşleme ────────────────────────────────────────────────

def normalize_inci_name(name: str) -> str:
    """
    INCI adını normalize et.
    Büyük/küçük harf, gereksiz boşluk, özel karakterleri temizle.
    """
    name = name.strip().lower()
    # Parantez içindeki açıklamaları koru ama normalize et
    name = re.sub(r'\s+', ' ', name)
    # Satır sonu karakterlerini kaldır
    name = name.replace('\n', ' ').replace('\r', '')
    return name


def parse_inci_text(raw_text: str) -> list[str]:
    """
    OCR'dan gelen ham metni INCI bileşen adlarına ayır.
    Virgül, noktalı virgül veya satır sonu ile ayrılmış listeyi parse eder.
    """
    # "Ingredients:" veya "İçindekiler:" gibi başlıkları kaldır
    text = re.sub(
        r'(?i)(ingredients?\s*:?\s*|içindekiler\s*:?\s*|composition\s*:?\s*)',
        '',
        raw_text
    )

    # Virgül veya noktalı virgülle ayır
    parts = re.split(r'[,;]', text)

    ingredients = []
    for part in parts:
        cleaned = part.strip()
        # Çok kısa veya anlamsız parçaları atla
        if len(cleaned) < 2:
            continue
        # Sayısal başlayan parçaları atla (CI numaraları hariç)
        if cleaned[0].isdigit() and not cleaned.upper().startswith("CI"):
            continue
        ingredients.append(cleaned)

    return ingredients


def lookup_ingredient(name: str) -> Optional[dict]:
    """
    INCI veritabanında bileşen ara.
    Tam eşleşme bulamazsa fuzzy matching ile en yakın sonucu döndür.
    """
    normalized = normalize_inci_name(name)

    # 1. Tam eşleşme
    if normalized in _inci_names_map:
        return _inci_names_map[normalized]

    # 2. Kısmi eşleşme (contains)
    for key, value in _inci_names_map.items():
        if normalized in key or key in normalized:
            return value

    # 3. Fuzzy matching
    all_names = list(_inci_names_map.keys())
    matches = get_close_matches(normalized, all_names, n=1, cutoff=0.7)
    if matches:
        return _inci_names_map[matches[0]]

    return None


# ─── Puanlama Motoru ─────────────────────────────────────────────

# Cilt tipine göre puan modifikatörleri
SKIN_TYPE_MODIFIERS = {
    "sensitive": {
        "irritant_high": -1.5,
        "irritant_medium": -0.8,
        "fragrance": -1.0,
        "alcohol": -1.0,
        "sulfate": -0.5,
    },
    "dry": {
        "alcohol": -1.0,
        "sulfate": -0.8,
        "humectant": +0.5,
        "emollient": +0.5,
    },
    "oily": {
        "emollient": -0.3,
        "silicone": -0.5,
        "oil": -0.3,
    },
    "combination": {
        "irritant_high": -0.5,
        "sulfate": -0.3,
    },
}


def _apply_skin_modifier(base_score: float, ingredient: dict, skin_type: Optional[str]) -> float:
    """Cilt tipine göre puanı modifiye et."""
    if not skin_type or skin_type not in SKIN_TYPE_MODIFIERS:
        return base_score

    modifiers = SKIN_TYPE_MODIFIERS[skin_type]
    score = base_score

    # İrritan seviyesine göre
    irritant = ingredient.get("irritant_level", "low")
    if f"irritant_{irritant}" in modifiers:
        score += modifiers[f"irritant_{irritant}"]

    # Kategorilere göre
    categories = ingredient.get("categories", [])
    for cat in categories:
        if cat in modifiers:
            score += modifiers[cat]

    # 0-5 arasında sınırla
    return max(0.0, min(5.0, round(score, 2)))


def _check_allergen_flag(ingredient: dict, user_allergies: list[str]) -> tuple[bool, Optional[str]]:
    """
    Bileşenin kullanıcının alerjenlerine uyup uymadığını kontrol et.
    """
    if not user_allergies:
        return False, None

    inci_name = ingredient.get("inci_name", "").lower()
    categories = [c.lower() for c in ingredient.get("categories", [])]
    is_allergen = ingredient.get("allergen", False)

    for allergy in user_allergies:
        allergy_lower = allergy.lower()
        # Alerjen adı bileşen adında geçiyor mu
        if allergy_lower in inci_name:
            return True, f"'{allergy}' alerjeninize uygun değil"
        # Alerjen adı kategorilerde var mı
        if allergy_lower in categories:
            return True, f"'{allergy}' kategorisinde alerjen tespit edildi"
        # Genel alerjen ise ve kullanıcı "allergen" belirtmişse
        if allergy_lower in ("allergen", "alerjen") and is_allergen:
            return True, "Bilinen alerjen bileşen"

    # Bileşenin kendisi alerjen olarak işaretli mi
    if is_allergen:
        # Spesifik allergen kategorilerini kontrol et
        allergen_categories = {"fragrance", "parfüm", "preservative", "dye", "colorant"}
        if any(cat in allergen_categories for cat in categories):
            for allergy in user_allergies:
                if allergy.lower() in {"parfüm", "fragrance", "koku", "boya", "koruyucu", "preservative"}:
                    return True, f"Alerjen bileşen: {ingredient.get('inci_name', '')}"

    return False, None


def calculate_analysis(
    raw_text: str,
    skin_type: Optional[str] = None,
    allergies: Optional[list[str]] = None,
    product_category: Optional[str] = None,
    product_name: Optional[str] = None,
) -> AnalysisResponse:
    """
    Ana analiz fonksiyonu.
    OCR metninden bileşenleri ayıklar, puanlar ve sonuç üretir.
    """
    if not allergies:
        allergies = []

    # 1. INCI metnini parse et
    parsed_names = parse_inci_text(raw_text)

    ingredients_result: list[IngredientDetail] = []
    unknown_ingredients: list[str] = []
    allergen_warnings: list[str] = []

    total_score = 0.0
    organic_count = 0
    synthetic_count = 0
    all_vegan = True
    scored_count = 0

    # 2. Her bileşeni analiz et
    for name in parsed_names:
        db_entry = lookup_ingredient(name)

        if db_entry is None:
            # Veritabanında bulunamadı
            unknown_ingredients.append(name)
            ingredients_result.append(IngredientDetail(
                inci_name=name,
                score=2.5,  # Bilinmeyen için nötr puan
                categories=["unknown"],
                description="Bu bileşen veritabanımızda bulunamadı.",
            ))
            total_score += 2.5
            scored_count += 1
            continue

        # Cilt tipine göre puanı modifiye et
        base_score = db_entry.get("score", 3.0)
        modified_score = _apply_skin_modifier(base_score, db_entry, skin_type)

        # Alerjen kontrolü
        is_flagged, flag_reason = _check_allergen_flag(db_entry, allergies)
        if is_flagged and flag_reason:
            allergen_warnings.append(flag_reason)

        # Organik/sentetik sayımı
        if db_entry.get("organic", False):
            organic_count += 1
        else:
            synthetic_count += 1

        if not db_entry.get("vegan", True):
            all_vegan = False

        total_score += modified_score
        scored_count += 1

        ingredients_result.append(IngredientDetail(
            inci_name=db_entry["inci_name"],
            score=modified_score,
            categories=db_entry.get("categories", []),
            allergen=db_entry.get("allergen", False),
            irritant_level=db_entry.get("irritant_level", "low"),
            vegan=db_entry.get("vegan", True),
            organic=db_entry.get("organic", False),
            description=db_entry.get("description", ""),
            is_flagged=is_flagged,
            flag_reason=flag_reason,
        ))

    # 3. Genel istatistikler
    overall_score = round(total_score / max(scored_count, 1), 2)
    total_known = organic_count + synthetic_count
    organic_ratio = round(organic_count / max(total_known, 1), 2)
    synthetic_ratio = round(synthetic_count / max(total_known, 1), 2)

    # 4. Özet mesaj oluştur
    summary = _generate_summary(overall_score, len(allergen_warnings), len(unknown_ingredients))

    # 5. Alternatif ürün önerisi (puan < 2.5 ise)
    alternatives = []
    if overall_score < 2.5 and product_category:
        alternatives = get_alternatives(product_category, min_score=3.5)

    return AnalysisResponse(
        ingredients=ingredients_result,
        overall_score=overall_score,
        organic_ratio=organic_ratio,
        synthetic_ratio=synthetic_ratio,
        vegan=all_vegan,
        allergen_warnings=allergen_warnings,
        unknown_ingredients=unknown_ingredients,
        alternatives=alternatives,
        summary=summary,
    )


def _generate_summary(score: float, warnings: int, unknowns: int) -> str:
    """Analiz sonucu için Türkçe özet oluştur."""
    parts = []

    if score >= 4.0:
        parts.append("✅ Bu ürün genel olarak çok güvenli görünüyor.")
    elif score >= 3.0:
        parts.append("👍 Bu ürün kabul edilebilir güvenlik seviyesinde.")
    elif score >= 2.0:
        parts.append("⚠️ Bu ürün bazı dikkat edilmesi gereken bileşenler içeriyor.")
    else:
        parts.append("❌ Bu ürün potansiyel olarak zararlı bileşenler içeriyor.")

    if warnings > 0:
        parts.append(f"🚨 {warnings} adet alerjen uyarısı tespit edildi!")

    if unknowns > 0:
        parts.append(f"❓ {unknowns} bileşen veritabanımızda bulunamadı.")

    return " ".join(parts)


# ─── Alternatif Ürün Önerisi ─────────────────────────────────────

def get_alternatives(category: str, min_score: float = 3.5, limit: int = 3) -> list[AlternativeProduct]:
    """
    Belirtilen kategoride, minimum puanın üzerindeki ürünleri öner.
    """
    matching = []

    for product in _products_db:
        if product.get("category", "").lower() == category.lower():
            if product.get("score", 0) >= min_score:
                matching.append(product)

    # En yüksek puandan düşüğe sırala
    matching.sort(key=lambda x: x.get("score", 0), reverse=True)

    return [
        AlternativeProduct(
            name=p["name"],
            brand=p["brand"],
            category=p["category"],
            score=p["score"],
            ingredient_count=len(p.get("ingredients", [])),
            key_ingredients=p.get("key_ingredients", [])[:5],
        )
        for p in matching[:limit]
    ]
