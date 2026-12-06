# PostgreSQL veri modeli

Flyway V1 katalog tablolarını, V2 kullanıcı ve tarama geçmişi tablolarını oluşturur. V3, bileşen ve ürün kaynak durumunu, ayrıca bileşen işlev etiketlerini ekler. Hibernate açılışta JPA eşlemelerini şemaya karşı doğrular. Şema değişiklikleri Flyway ile sürümlenir.

```mermaid
erDiagram
    INGREDIENTS ||--o{ INGREDIENT_ALIASES : has
    INGREDIENTS ||--o{ PRODUCT_INGREDIENTS : appears_in
    PRODUCTS ||--o{ PRODUCT_INGREDIENTS : lists
    USERS ||--o{ SCAN_HISTORY : owns
    PRODUCTS o|--o{ SCAN_HISTORY : matches
```

| Tablo | Alanlar ve kısıtlar |
|---|---|
| `ingredients` | `bigint` identity PK. INCI adı, benzersiz normalize ad ve kaynak referansı boş olmayan `text` alanlarıdır. |
| `ingredient_aliases` | `bigint` identity PK. Bileşen FK, görünen takma ad ve benzersiz normalize takma ad. Bileşen silinirse takma adlar silinir. |
| `products` | `bigint` identity PK. Marka, ad, kategori ve kaynak referansı boş olmayan `text` alanlarıdır. Marka, ad ve kategori birleşimi katalog içinde benzersizdir. |
| `product_ingredients` | `bigint` identity PK. Ürün ve bileşen FK'leri zorunludur. Etiket sırası 1'den başlayan pozitif `integer` değeridir ve ürün içinde benzersizdir. Ürün silinirse satırlar silinir. Kullanılan bileşenin silinmesi engellenir. |
| `users` | Uygulamanın ürettiği rastgele `uuid` PK. Kimlik, oturum veya profil bilgisi içermeyen bir ilişki noktasıdır. |
| `scan_history` | `bigint` identity PK. Kullanıcı FK zorunlu, ürün FK isteğe bağlıdır. Tarama zamanı `timestamp with time zone` olarak tutulur ve Java tarafında `Instant` kullanılır. Kullanıcı silinirse geçmiş satırları silinir. Ürün silinirse ürün bağlantısı boş kalır. |

PK ve benzersizlik kısıtları kendi indekslerini oluşturur. Takma ad ve ürün bileşeni tablolarında bileşen FK indeksleri vardır. Ürün ve sıra benzersizlik indeksi etiket sırası sorgusunu da karşılar. Tarama geçmişi `(user_id, scanned_at DESC, id DESC)` üzerinden sayfalanır. Kimlik, aynı saniye veya zaman damgasına sahip taramalar için sıralamayı kararlı tutar. Ürün FK indeksi ürün silme ve ürün bazlı sorguları destekler.

Tarama geçmişinde ürün ilişkisinin boş olması eşleşmeyen taramalara izin verir. Ham OCR metni, görsel, kişisel profil, e-posta, parola, token ve sağlık bilgileri bu şemada tutulmaz. Katalog satırındaki kaynak referansı, kökeni izlemek içindir. Bilimsel doğrulama kaydı sayılmaz.

## Yerel geliştirme ve test

PostgreSQL 17 ile doğrulama yapılır. PostgreSQL yönetici oturumunda geliştirme için boş bir veritabanı ve ayrı bir rol oluşturun. Örneğin `psql` içinde şu komutları kullanabilirsiniz.

```sql
CREATE ROLE cosmetic_dev LOGIN;
\password cosmetic_dev
CREATE DATABASE cosmetic_analysis OWNER cosmetic_dev;
```

Test için aynı adımları ayrı bir rol ve veritabanı adıyla uygulayın. Parolayı etkileşimli istemde ayarlayın. Uygulama ve testler `DB_URL`, `DB_USERNAME` ve `DB_PASSWORD` değişkenlerini kullanır. Flyway, verilen rol ile şemayı oluşturup migration geçmişini kaydeder. Repository testleri gerçek PostgreSQL kullanır ve test satırlarını işlem sonunda geri alır. Flyway şeması test veritabanında kalır.

## Eski katalog aktarımı

- `backend/data/ingredients.json` dosyasında 106 kayıt var. Kayıtlar `inci_name`, açıklama, kategori listesi, alerjen, organik ve vegan bayrakları, tahriş seviyesi ve puan içeriyor. Ayrı takma ad listesi bulunmuyor.
- `backend/data/products.json` dosyasında 30 ürün var. Marka, ad, kategori, puan, sıralı bileşen adları ve öne çıkan bileşenler bulunuyor.
- Kaynak referansı dosya SHA-256 özeti ve kayıt numarasını içerir. Adlar NFKC, büyük/küçük harf, boşluk ve noktalama normalizasyonuyla karşılaştırılır. Görünen etiket korunur. Çakışan kayıt incelenene kadar mevcut satır korunur.
- Bu kuralla 238 ürün bileşeni girdisinden 22'si kanonik adla eşleşmiyor. Bunlar 11 üründe bulunuyor. Eşleşmeyen girdiler raporlanır. İlgili ürünler, bütün etiket sırası güvenilir şekilde kurulana kadar bekletilir. Yaklaşık eşleşmeler otomatik kayda dönüşmez.
- Aktarım önce bileşenleri, sonra tamamı eşleşen ürünleri ve sıralı bağlantıları yazar. Önceden girilmiş takma adları kullanır. `source_status` eski kayıtlar için `UNVERIFIED` değerindedir. `reported_functions` seçili eski işlev etiketlerini JSON dizisi olarak taşır. Skorlar, sağlık iddiaları ve eski sınıflandırmalar dışarıda kalır.
- Flyway migration'ları şemayı kurar. JSON verisi ayrı bir komutla yüklenir. Komut, aktarım sayıları ve çözülemeyen adların JSON raporunu verir. Eski SQLite dosyasından veri aktarılmaz. Çalıştırma adımları [ANALYSIS_ENGINE.md](ANALYSIS_ENGINE.md) dosyasındadır.
