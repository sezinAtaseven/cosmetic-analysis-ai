# Kozmetik Analiz AI <3

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org)
[![JWT](https://img.shields.io/badge/JWT-black?style=for-the-badge&logo=JSON%20web%20tokens)](https://jwt.io)

Kozmetik ve kişisel bakım ürünlerinin içerik listelerini (INCI) optik karakter tanıma (OCR) teknolojisiyle tarayan, bileşen güvenlik profillerini analiz eden ve kullanıcıların cilt tipine/alerjen hassasiyetine göre kişiselleştirilmiş skorlama sunan tam katmanlı (Full-Stack) bir mobil ve web uygulamasıdır.

Uygulama, modern yazılım mimarileri (Clean Architecture, State Management) kullanılarak, estetik bir kullanıcı deneyimi (Coquette UI/UX Tasarım Sistemi) ile harmanlanarak geliştirilmiştir.

---

##  Sistem Mimarisi & Teknik Detaylar (Architectural Overview)

Proje, **Separation of Concerns (Sorumlulukların Ayrılması)** prensibine tam uyumlu şekilde iki ana katmandan oluşmaktadır:

### 1. Backend (FastAPI & Python Engine)
* **Asenkron Yapı:** FastAPI'nin asenkron yetenekleri kullanılarak yüksek performanslı ve düşük gecikmeli bir API mimarisi kurulmuştur.
* **Gelişmiş Metin İşleme & Bulanık Eşleşme (Fuzzy Matching):** OCR servislerinden gelen ham metinler reguler ifadelerle (Regex) normalize edilir. Veritabanındaki INCI (International Nomenclature Cosmetic Ingredient) adlarıyla tam eşleşme sağlanamadığı durumlarda `difflib.get_close_matches` algoritması kullanılarak yüksek doğrulukta esnek arama gerçekleştirilir.
* **Kişiselleştirilmiş Puanlama Motoru (Custom Rule Engine):** Statik içerik puanları, kullanıcının profilindeki cilt tipine (Hassas, Kuru, Yağlı, Karma) ve dinamik modifikatör matrislerine göre gerçek zamanlı olarak manipüle edilir.
* **Güvenlik & Rol Yönetimi:** Kullanıcı oturumları `PyJWT` kütüphanesi ve `OAuth2PasswordBearer` mimarisi kullanılarak JWT (JSON Web Token) bilet sistemiyle korunmaktadır. Veritabanı katmanında şifre güvenliği `passlib` (sha256_crypt) ile hash'lenerek sağlanmaktadır.
* **Veri Yönetimi:** `SQLAlchemy` ORM mimarisi ile veri modelleri soyutlanmış, ilişkisel veritabanı yapısı optimize edilmiştir.

### 2. Frontend (Flutter & Dart Cross-Platform)
* **Mimari Yapı:** Feature-First (Özellik Odaklı) klasör yapısı kullanılarak projenin ölçeklenebilirliği artırılmıştır (`core`, `models`, `providers`, `screens`, `services`, `widgets`).
* **Durum Yönetimi (State Management):** Uygulamanın durum yönetimi, reaktif, test edilebilir ve asenkron veri akışlarına tam uyumlu olan **Riverpod** kütüphanesi ile mimariye entegre edilmiştir.
* **Ağ Katmanı & Oturum Yönetimi:** `http` paketi üzerinden servis tabanlı soyutlama yapılmıştır. JWT token'ları `Flutter Secure Storage` (veya ilgili lokal mekanizmalar) üzerinden persistence edilerek istek başlıklarına (Interceptor mantığıyla) otomatik olarak eklenir.

---

## Tasarım Sistemi: Coquette Aesthetic UI/UX

Uygulamanın görsel dili, geleneksel karanlık/keskin temaların dışına çıkılarak, **"Coquette" (Zarif, Pastel ve Minimalist)** tasarım trendine göre özel olarak tasarlanmıştır.

* **Renk Paleti:** Marka kimliği; pastel pembe tonları (`0xFFF8BBD0`, `0xFFF06292`), derin vişne/mürdüm aksanları (`0xFF880E4F`) ve doğal bileşen dengesini simgeleyen pastel yeşillerle kurulan yüksek kontrastlı bir kontrast üzerine oturtulmuştur.
* **Tipografi:** Başlıklarda el yazısı zarafetini temsil eden `GoogleFonts.parisienne`, gövde metinlerinde ise okunaklılığı maksimize eden geometrik sans-serif `GoogleFonts.montserrat` yapıları hiyerarşik olarak kullanılmıştır.
* **Görsel Kontrast:** Aydınlık zeminler üzerindeki metinlerin okunabilirliği (WCAG standartlarına uygun olarak) `FontWeight` optimizasyonları ve derin kahve aksanları (`AppTheme.textDarkBrown`) ile güvenceye alınmıştır.

---

## Temel Özellikler (Key Features)

- [x] **Canlı Kamera / OCR Tarama:** Cihaz kamerasından içerik listesini gerçek zamanlı okuma ve parse etme.
- [x] **Kişiselleştirilmiş Alerjen Kontrolü:** Profilde belirtilen alerjen maddeler üründe tespit edildiğinde dinamik uyarı kartları (Flag System) üretme.
- [x] **Doğal / Sentetik & Vegan Analizi:** Ürünün organiklik oranını ilerleme çubukları (Linear Progress) ile görselleştirme.
- [x] **Alternatif Ürün Önerici:** Güvenlik skoru eşik değerinin (Threshold: 2.5) altında kalan ürünler için aynı kategoriden temiz içerikli alternatifleri listeleme.
- [x] **Gelişmiş Kimlik Doğrulama:** Tamamen güvenli Register/Login ve profil güncelleme döngüsü.

---

##  Kurulum ve Başlatma (Installation & Setup)

### Gereksinimler
* Python 3.10+
* Flutter SDK (Latest Stable Channel)
* Git

### 1. Deponun Klonlanması
```bash
git clone [https://github.com/sezinAtaseven/kozmetik-analiz-ai.git](https://github.com/sezinAtaseven/kozmetik-analiz-ai.git)
cd kozmetik-analiz-ai