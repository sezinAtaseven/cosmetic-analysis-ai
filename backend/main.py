"""
Kozmetik İçerik Analizi — FastAPI Backend
=========================================
Ana uygulama giriş noktası.
CORS, router'lar ve veritabanı başlatma işlemlerini yönetir.
"""

from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from database import engine, Base
from analysis_engine import initialize_data
from routers import auth_router, profile_router, analysis_router
from fastapi.middleware.cors import CORSMiddleware


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Uygulama başlangıç ve kapanış işlemleri."""
    # Başlangıç: DB tablolarını oluştur ve veriyi yükle
    Base.metadata.create_all(bind=engine)
    initialize_data()
    print("✅ Veritabanı ve bileşen verisi hazır!")
    yield
    # Kapanış
    print("👋 Uygulama kapatılıyor...")


app = FastAPI(
    
    title="Kozmetik İçerik Analizi API",
    description=(
        "Kozmetik ürünlerin INCI bileşen listesini analiz eder, "
        "güvenlik puanı verir ve alternatif ürünler önerir."
    ),
    version="1.0.0",
    lifespan=lifespan,
)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ─── CORS Ayarları ───────────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Geliştirme aşamasında tüm origin'lere izin ver
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ─── Router'ları Ekle ────────────────────────────────────────────
app.include_router(auth_router.router)
app.include_router(profile_router.router)
app.include_router(analysis_router.router)


@app.get("/", tags=["Genel"])
def root():
    """API sağlık kontrolü."""
    return {
        "message": "Kozmetik İçerik Analizi API'sine hoş geldiniz! 🧴",
        "docs": "/docs",
        "version": "1.0.0",
    }


@app.get("/health", tags=["Genel"])
def health_check():
    """Sağlık kontrolü endpoint'i."""
    return {"status": "healthy", "service": "kozmetik-api"}
