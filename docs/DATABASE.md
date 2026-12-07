# PostgreSQL veri modeli

## Toplu kanıt kaynakları

V7, Avrupa Komisyonunun **2006/257/EC** kararındaki tarihsel INCI, CAS, EC ve formül işlevlerini kullanır. Aynı INCI adı birden çok kimliğe aitse kimlik satırları ayrı tutulur. Tarihsel mevzuat alanı içe aktarılmaz. Bir yüzey aktif madde etiketi tahriş veya sertlik etiketi üretmez. Nötr işlev tek başına puanlanmaz. Nem tutucu, nemlendirici, antioksidan, yumuşatıcı ve yatıştırıcı işlevleri mevcut puan katsayılarını kullanabilir. Daha önce puanlanan maddelerin mevcut puan kuralları korunur. [Karar](https://eur-lex.europa.eu/eli/dec/2006/257/oj/eng) · [Yeniden kullanım koşulları](https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en)

Resmî İngilizce XHTML, Yayınlar Ofisinin `https://publications.europa.eu/resource/celex/32006D0257` adresinden `Accept: application/xhtml+xml` ve `Accept-Language: en` başlıklarıyla alınabilir. `python tools/extract_eu_evidence.py functions kaynak.xhtml tools/eu_functions.sql çıktı.sql` aynı Flyway verisini üretir. `tools/catalog_coverage.sql`, erişilebilen katalogda kaynak, kanıt türü, kategori ve etiket başına benzersiz bileşenleri sayar.

V8, **AB 2023/1545** Ek III koku alerjeni kayıtlarından, standart durulanan ve ciltte kalan ürün bildirim eşiklerini içeren satırları kullanır. Kaynak INCI adı ile eşleşir. Mevcut CAS veya EC verisi çelişiyorsa kayıt atlanır. Tek CAS ve tek EC ile iki kimlik birlikte tek bir tarihsel INCI adına karşılık geldiğinde kimlik eşleşmesi de kullanılabilir. Bildirim eşiği bir güvenlik sınırı değildir. CELEX `32023R1545` belgesi ve `allergens` seçeneği ile aynı SQL yeniden üretilebilir. [Resmî ek](https://eur-lex.europa.eu/eli/reg/2023/1545/oj/eng)

V9, **1 Eylül 2025 tarihli CLP Ek VI** sürümünden seçilen kanserojenlik, tahriş, temas duyarlılığı ve toksikoloji kodlarını alır. Tek CAS ve tek EC numarası birlikte tek bir INCI adına bağlanmalı ve o adın diğer kimlikleriyle çelişmemelidir. Tehlike kodları, ek notlar ve özel koşullar korunur. Bu madde sınıflandırmaları bitmiş ürün riskine çevrilmez ve puana katılmaz. CELEX `02008R1272-20250901` belgesi ve `clp` seçeneği ile aynı SQL yeniden üretilebilir. [CLP sürümü](https://eur-lex.europa.eu/eli/reg/2008/1272/2025-09-01/eng) · [EUR-Lex kullanım koşulları](https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en)

Son yerel ölçümde 30.423 bileşenin 6.751'inde kaynaklı formül işlevi, 208'inde bilimsel kanıt, 86'sında mevzuat kanıtı ve 1.581'inde puanlanabilir kanıt vardı. Sayımlar birbiriyle örtüşebilir.

## Resmî AB sözlüğü

- [AB 2025/1175](https://eur-lex.europa.eu/eli/dec_impl/2025/1175/oj/eng) kararının İngilizce ekindeki 30.418 numaralı ad satırı kullanılır. Kaynak Avrupa Komisyonudur. [EUR-Lex yeniden kullanım koşulları](https://eur-lex.europa.eu/content/legal-notice/legal-notice.html?locale=en) ve [2011/833/EU kararı](https://eur-lex.europa.eu/eli/dec/2011/833/oj/eng) bu aktarım için esas alındı.
- [Yayınlar Ofisi Cellar XHTML belgesini](https://publications.europa.eu/resource/cellar/e1a01393-5d26-11f0-a9d0-01aa75ed71a1.0006.03/DOC_1) indirdikten sonra `python tools/extract_eu_glossary.py kaynak.xhtml backend-java/src/main/resources/catalog/eu-2025-1175.tsv` komutu numaraları ve etiket adlarını çıkarır. Biçim UTF-8 TSV'dir ve boşluklar normalleştirilir. Paketlenen dosyanın SHA-256 özeti `570bcca75cda8045d2fb6b3e76e0d4318c88177a364431cebded89de6098d466`.
- Flyway V4, adı yayın girdi numarasıyla bileşene bağlar. Aktarım mevcut kanonik adları, eş anlamlıları, ürünleri ve kanıtları korur. Birden fazla kaynak girdisi aynı bileşene bağlanabilir. Sözlükte yer alan adlar, V3 alanında `UNVERIFIED` kalır. Bu alan bilimsel değerlendirme durumunu gösterir.
- `ingredient_tag_evidence` tablosu etiket, kaynak, atıf, açıklama, kullanım koşulları ve inceleme durumunu kaydeder. PubChem için her sağlayıcının koşulları ayrı değerlendirilir. ECHA koşulları veri tabanının tamamının veya önemli kısmının toplu yeniden kullanımını kapsam dışında bırakır. SCCS görüşleri ve CIR değerlendirmeleri ayrı belge düzeyinde incelenecek. Bu aşamada bu kaynaklardan bilimsel iddia veya toplu veri eklenmedi. [PubChem kaynak koşulları](https://pubchem.ncbi.nlm.nih.gov/docs/data-sources) · [ECHA koşulları](https://echa.europa.eu/legal-notice)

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
