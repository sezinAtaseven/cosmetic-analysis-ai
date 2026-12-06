# Cosmetic Analysis 2.0 mimarisi

## Çalışma modeli

Java 17 ve Spring Boot 4.2.0 ile geliştirilen backend, tek bir çalıştırılabilir Maven artefaktı olarak dağıtılan modüler monolittir. Flutter Mobile ve Flutter Web aynı Java JSON REST API sözleşmesini kullanır. Mobil OCR cihazda çalışır. Web, manuel metin girişi kullanır. [Arayüz kılavuzu](UI_UX.md) Modüller iş alanlarına göre ayrılır. Her modül, ihtiyaç duyduğu katmanları kendi paketi altında oluşturur. Maven Wrapper 3.3.4, Maven 3.10.2 dağıtımını ve SHA-256 özetini sabitler.

Spring Web MVC HTTP katmanını sağlar. PostgreSQL ilişkisel veriyi tutar. Spring Data JPA kalıcılık katmanını sağlar ve Flyway şemayı sürümler. Hibernate açılışta şemayı doğrular. Katalog, kullanıcı ve tarama geçmişi kendi entity ve repository paketlerinde yer alır. Şema ve aktarım planı [DATABASE.md](DATABASE.md) dosyasındadır. Spring Security, kimlik doğrulama ve yetkilendirme aşamasında eklenecek.

## Bileşenlerin sorumlulukları

| Bileşen | Sorumluluk |
|---|---|
| `controller` | HTTP rotalarını ve durum kodlarını yönetir. İstekleri DTO olarak alır ve iş akışlarını servislere devreder. |
| `service` | Kullanım senaryolarını, iş kurallarını ve işlem sınırlarını yönetir. |
| `repository` | Veritabanı erişimini ve sorguları kapsüller. |
| `entity` | Kalıcı alan nesnelerini ve ilişkilerini JPA üzerinden eşler. |
| `dto` | İstek ve yanıt sözleşmelerini tanımlar. |
| `configuration` | Ortam ayarlarını ve modüllerin ihtiyaç duyduğu Spring yapılandırmasını kapsar. |
| `exception` | MVC hatalarını ortak Problem Details biçiminde sunar. Beklenmeyen hatalarda istemci genel bir 500 açıklaması alır. |
| `analysis` | İçerik metnini ayrıştırır, katalogla eşleştirir ve adayları, kaynakları ve veri kapsamını REST yanıtına taşır. |

Sağlık modülü bir controller ve yanıt DTO’sundan oluşur. `GET /api/health` HTTP 200 ve `{"status":"UP"}` döndürür. Bu sözleşme HTTP uygulamasının çalıştığını gösterir. Uygulama açılışta PostgreSQL bağlantısı, migration ve şema doğrulaması gerektirir. Sağlık endpoint’i çalışma sırasında PostgreSQL sorgusu çalıştırmaz.

`application.properties` varsayılan ayarları tanımlar. `SERVER_ADDRESS` varsayılan olarak `127.0.0.1`, `SERVER_PORT` ise `8080` değerini kullanır. PostgreSQL bağlantısı için DB_URL, DB_USERNAME ve DB_PASSWORD zorunludur. Dağıtım ve CI, değerleri kendi ortamından sağlayabilir.

Katalog modülü, kaynak ve doğrulama durumunu Flyway V3 ile saklar. Eski veri, isteğe bağlı bir komutla tek işlemde aktarılır. Analiz modülü katalog ve takma adları aynı salt okunur PostgreSQL anlık görüntüsünden alır. Ham etiket parçaları ve hassasiyet isimleri sadece istek ve yanıtta bulunur. API sözleşmesi [ANALYSIS_ENGINE.md](ANALYSIS_ENGINE.md) dosyasındadır.

Python API’den geçişte HTTP/JSON sözleşmeleri ve kayıt içeren tarama geçmişi için regresyon doğrulaması yapılacak. Bilinen Pydantic v2 uyumsuzluğu [teknik incelemede](TECHNICAL_AUDIT.md) belgelenmiştir.
