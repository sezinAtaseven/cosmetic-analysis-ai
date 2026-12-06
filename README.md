# Cosmetic Analysis

Kozmetik ürün etiketlerini tarayan ve INCI içeriklerini kullanıcı profiline göre değerlendiren uygulama. Mevcut analiz, katalog verisi ve sabit kurallarla çalışır. Sonuçlar katalog kapsamına ve OCR kalitesine bağlıdır.

| Alan | Mevcut uygulama | V2 hedefi |
|---|---|---|
| Backend | Python, FastAPI, SQLAlchemy ve Pydantic | Java ve Spring Boot |
| Arayüz | Flutter, Dart ve Riverpod | Flutter korunarak UI/UX, erişilebilirlik ve insan-bilgisayar etkileşimi yeniden ele alınacak |
| Veritabanı | Yerel SQLite | PostgreSQL ve sürümlü veri geçişleri |
| Analiz | Cihazda Google ML Kit OCR, JSON katalogları ve kurallı puanlama | Bilimsel kaynakları ve eşleşme belirsizliğini gösteren açıklanabilir motor |

V2, bilinmeyen içerikler için kesin güvenlik iddiaları üretmeyecek. Geliştirme sırası [ROADMAP.md](ROADMAP.md), değişiklikler [CHANGELOG.md](CHANGELOG.md) ve bilinen sorunlar [teknik inceleme](docs/TECHNICAL_AUDIT.md) dosyasında yer alır.

## Mevcut uygulamayı yerelde çalıştırma

Git, Python 3.12, Flutter 3.38.4 veya üzeri ve Dart 3.10.8 ile uyumlu bir Flutter SDK gerekir. Android geliştirme için ayrıca Android SDK ve JDK 17 gerekir. iOS için macOS ve Xcode gerekir. OCR akışı Google ML Kit üzerinden mobil platformları hedefler.

### Backend

PowerShell ile depo kökünden başlayın.

```powershell
git clone https://github.com/sezinAtaseven/cosmetic-analysis-ai.git
cd cosmetic-analysis-ai/backend
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
$env:JWT_SECRET_KEY = (& .\.venv\Scripts\python.exe -c "import secrets; print(secrets.token_urlsafe(48))")
.\.venv\Scripts\python.exe -m uvicorn main:app
```

Örnekteki atama, geçerli PowerShell oturumunda yeni bir yerel anahtar üretir. Anahtar en az 32 UTF-8 baytı olmalı. Oturumlar arasında aynı token'ların çalışması gerekiyorsa anahtarı korumalı bir yapılandırma üzerinden backend işlemine aktarın. Kök dizindeki `.env.example` değişken adını belgeler. Düz `uvicorn` komutu `.env` dosyasını otomatik yüklemez.

API belgeleri yerelde `http://127.0.0.1:8000/docs` adresindedir. SQLite dosyası backend çalışma dizininde oluşturulur. Mevcut bir yerel veritabanı varsa aynı dosya kullanılır.

### Flutter

Ayrı bir terminalde depo kökünden çalıştırın.

```powershell
cd kozmetik_ui
flutter pub get
flutter run
```

Mevcut istemci [constants.dart](kozmetik_ui/lib/core/constants.dart) içindeki geliştirme API adresini kullanır. Adres ve backend dinleme arayüzü seçilen cihazdan erişilebilir olmalıdır. Yerel adres ayarlarını commit'e dahil etmeyin. iOS kamera/galeri izinleri ve platforma göre ağ ayarları için teknik incelemedeki açık maddelere bakın.

## Geliştirme

[AGENTS.md](AGENTS.md) aşama kapsamını, test ve commit kurallarını açıklar. Geçmişteki hassas veri giderilene ve kullanıcı onay verene kadar GitHub'a push yapılmaz.

## V2 Java backend

Java 17 JDK ile depo kökünden çalıştırın. Maven Wrapper ilk çalıştırmada Maven dağıtımını ve bağımlılıkları indirir.

```powershell
cd backend-java
.\mvnw.cmd clean verify
.\mvnw.cmd spring-boot:run
```

Linux ve macOS için aynı komutlarda `./mvnw` kullanın. Uygulama başladıktan sonra `http://127.0.0.1:8080/api/health` adresi HTTP 200 ve `{"status":"UP"}` döndürür. Dinleme adresi ve port `SERVER_ADDRESS` ve `SERVER_PORT` ortam değişkenleriyle ayarlanabilir. Mimari ve aşama kapsamı [ARCHITECTURE.md](docs/ARCHITECTURE.md) dosyasındadır.

## V2 yayınlama planı

Flutter Web ve Cloudflare Pages, Spring Boot ve Render, PostgreSQL ve Neon ile GitHub Actions planlanan yayınlama seçenekleridir. Ayrıntılar [yol haritasında](ROADMAP.md) yer alır.

Mevcut Python backend'inde kayıt içeren tarama geçmişi Pydantic v2 uyumsuzluğu nedeniyle hata verebilir. Ayrıntılar [teknik incelemede](docs/TECHNICAL_AUDIT.md) yer alır.
