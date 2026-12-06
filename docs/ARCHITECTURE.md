# Cosmetic Analysis 2.0 mimarisi

## Çalışma modeli

Java 17 ve Spring Boot 4.2.0 ile geliştirilen backend, tek bir çalıştırılabilir Maven artefaktı olarak dağıtılan modüler monolittir. Flutter Mobile ve Flutter Web aynı JSON REST API sözleşmesini kullanacak. Modüller iş alanlarına göre ayrılır. Her modül, ihtiyaç duyduğu katmanları kendi paketi altında oluşturur. Maven Wrapper 3.3.4, Maven 3.10.2 dağıtımını ve SHA-256 özetini sabitler.

Bu aşamada Spring Web MVC ve JUnit tabanlı test altyapısı kullanılıyor. Kalıcılık aşamasında PostgreSQL ilişkisel veriyi tutacak, Spring Data JPA sorgu ve kalıcılık katmanını sağlayacak, Flyway şema değişikliklerini sürümleyecek. Spring Security, kimlik doğrulama ve yetkilendirme aşamasında eklenecek.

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
| `analysis` | Katalog eşleştirmesi, puanlama ve sonuç gerekçelerini kapsayacak iş modülüdür. |

Sağlık modülü bir controller ve yanıt DTO’sundan oluşur. `GET /api/health` HTTP 200 ve `{"status":"UP"}` döndürür. Bu sözleşme HTTP uygulamasının çalıştığını gösterir. Veritabanı ve diğer harici servisler eklendiğinde hazır olma kontrolleri ayrıca tasarlanacaktır.

`application.properties` varsayılan ayarları tanımlar. `SERVER_ADDRESS` varsayılan olarak `127.0.0.1`, `SERVER_PORT` ise `8080` değerini kullanır. Dağıtım ve CI, değerleri kendi ortamından sağlayabilir.

Python API’den geçişte HTTP/JSON sözleşmeleri ve kayıt içeren tarama geçmişi için regresyon doğrulaması yapılacak. Bilinen Pydantic v2 uyumsuzluğu [teknik incelemede](TECHNICAL_AUDIT.md) belgelenmiştir.
