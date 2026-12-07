# Kozmetik içerik analiz motoru

## Kataloğu yükleme

Java backend dizininde, hedef PostgreSQL veritabanının `DB_URL`, `DB_USERNAME` ve `DB_PASSWORD` değişkenleri ayarlandıktan sonra çalıştırın.

```powershell
.\mvnw.cmd clean verify
java -jar target/backend-java-0.1.0-SNAPSHOT.jar --spring.main.web-application-type=none --catalog.import.enabled=true --catalog.import.directory=../backend/data
```

Testler için ayrı bir PostgreSQL veritabanı kullanın. Derleme tamamlandıktan sonra aktarım komutu için bağlantıyı hedef geliştirme veritabanına çevirin. Komut, otomatik web başlatma yerine tek seferlik katalog aktarımı yapar ve JSON raporu üretir. Normal API başlangıcı katalog aktarımını tetiklemez.

Aktarım tek işlemde yürür. Bileşenler normalize INCI anahtarıyla, ürünler marka, ad ve kategoriyle benzersizdir. Çakışma halinde mevcut satır, kaynak ve ürün etiket listesi korunur. Yeniden çalıştırma kayıt eklemez. Mevcut ürünleri güncellemek veya silmek ayrı bir inceleme gerektirir. Ürün listesinin tamamı çözülemezse ürün eklenmez ve `unresolvedNames` alanı marka, ürün, 1 tabanlı etiket sırası ve eşleşmeyen adı verir. Yalnızca tam ad ve mevcut takma ad eşleşmeleri aktarımda kullanılır.

İlk yüklemede 106 bileşen, 19 ürün ve 154 ürün-bileşen bağlantısı eklenir. 11 ürün, 22 eşleşmeyen bileşen girdisi nedeniyle bekler. Eski JSON'da takma ad listesi bulunmadığından aktarım takma ad üretmez. Kaynak referansı dosya adı, dosya SHA-256 özeti ve 1 tabanlı kayıt numarasından oluşur. Aktarılan kayıtlar `UNVERIFIED` durumundadır. Katalog işlevleri eski kategorilerdeki seçili işlev etiketlerinden gelir. Puanlar, sağlık iddiaları, açıklamalar ve vegan/organik bayrakları taşınmaz.

## Ayrıştırma ve eşleştirme

Ayrıştırıcı baştaki etiket başlığını karşılaştırmadan çıkarır. Virgül, noktalı virgül, satır sonu ve madde işaretleri girişleri ayırır. Dengeli parantezler, köşeli ve süslü ayraçlar içindeki virgüller korunur. Sayısal konum belirteçlerindeki virgüller ve katalogda kayıtlı çok parçalı adlar birleştirilir. Katalogda bulunmayan, sayısal belirteç içermeyen ve parantez dışındaki virgülün bir isme ait olup olmadığı her zaman belirlenemez. Bu durumda giriş bölünür. Orijinal parçalar yanıt için korunur ve geçerli tekrarlar normalize anahtara göre aynı girdide gruplanır.

NFKC, büyük/küçük harf, Unicode boşluklar ve bazı noktalama çeşitleri karşılaştırmayı tutarlı hale getirir. Tam kanonik ad önce, takma ad ikinci kontrol edilir. Ardından Levenshtein düzenleme uzaklığı kullanılır. Beş karakterden kısa girişler aday üretmez. 5–11 karakterde bir, 12 ve üzerinde iki düzenlemeye kadar izin verilir. Sayı dizisi korunur ve alt benzerlik sınırı 0,80'dir. Benzerlik değeri `1 − düzenleme uzaklığı / uzun olan adın karakter sayısı` olarak hesaplanır. En fazla üç aday, benzerlik ve ad sırasıyla döner. Alt dize eşleştirmesi yapılmaz. Adaylar kullanıcı onayı ister ve eşleşme kapsamına girmez.

Hassasiyet karşılaştırması, kullanıcının ilettiği tam ad veya aynı bileşene ait katalog takma adı üzerinden yapılır. Katalogda yer almayan bir tam metin eşitliği de bilgilendirici olarak dönebilir. Örneğin `paraben`, `Methylparaben` ile otomatik eşleşmez. Bir aday, kendi başına hassasiyet bildirimi oluşturmaz. Ham parçalar ve hassasiyet girdileri veritabanına yazılmaz.

## API sözleşmesi

`POST /api/v1/analysis` JSON alır ve üyelik gerektirmez. `text` zorunludur ve en fazla 10.000 UTF-16 birimidir. Ayraçlar çıkarıldıktan sonra en fazla 100 dolu parça kabul edilir. 160 birimden uzun veya geçersiz parçalar, başka geçerli girdi varsa yanıtta `INVALID` olarak görünür. İsteğe bağlı `sensitivities` listesi, her biri en fazla 160 birim olan 20 dolu ad kabul eder. Geçerli girdi içermeyen, sınırları aşan veya yapısal olarak geçersiz istekler HTTP 400 Problem Details üretir.

```json
{"text":"Aqua, Glycerln, Unknown XYZ","sensitivities":["Aqua"]}
```

HTTP 200 yanıtı `Cache-Control: no-store` içerir. Kısaltılmış örnek, kaynak referansındaki özet yer tutucuyla gösterilmiştir.

```json
{
  "items": [
    {
      "fragments": ["Aqua"],
      "method": "EXACT",
      "similarity": 1.0,
      "ingredient": {
        "inciName": "Aqua",
        "sourceRef": "ingredients.json@sha256:<digest>#row=2",
        "sourceStatus": "UNVERIFIED",
        "reportedFunctions": ["solvent"]
      },
      "uncertainty": "NONE",
      "candidates": [],
      "sensitivityMatch": true
    },
    {
      "fragments": [" Glycerln"],
      "method": "FUZZY",
      "similarity": 0.875,
      "ingredient": null,
      "uncertainty": "CONFIRMATION_REQUIRED",
      "candidates": [
        {
          "ingredient": {
            "inciName": "Glycerin",
            "sourceRef": "ingredients.json@sha256:<digest>#row=3",
            "sourceStatus": "UNVERIFIED",
            "reportedFunctions": ["humectant"]
          },
          "similarity": 0.875
        }
      ],
      "sensitivityMatch": false
    },
    {
      "fragments": [" Unknown XYZ"],
      "method": "NONE",
      "similarity": null,
      "ingredient": null,
      "uncertainty": "UNMATCHED",
      "candidates": [],
      "sensitivityMatch": false
    }
  ],
  "coverage": {
    "catalogSize": 106,
    "uniqueValid": 3,
    "matched": 1,
    "needsConfirmation": 1,
    "unmatched": 1,
    "invalidFragments": 0,
    "duplicateFragments": 0
  },
  "claims": {
    "vegan": "INSUFFICIENT_EVIDENCE",
    "organic": "INSUFFICIENT_EVIDENCE",
    "natural": "INSUFFICIENT_EVIDENCE"
  }
}
```

Yanıt ayrıca `limits` alanında analiz sınırlarını açıklar. `coverage.matched` sadece benzersiz tam ad ve takma ad eşleşmelerini sayar. `ingredient` bu iki yöntemde doludur. `similarity` aday olduğunda en yüksek aday değerini, eşleşme yoksa `null` değerini alır. `uncertainty` ad eşleşmesine, `sourceStatus` katalog kaynağının doğrulanma durumuna aittir. Konsantrasyon ve kullanım bilinmediğinden ürün güvenlik puanı veya güvenli/zararlı sonucu üretilmez.

## Regresyon ölçümü

| Test girdileri | Beklenen | Gerçekleşen |
|---|---|---|
| Aqua, Water takma adı, Limonene | Üç doğru katalog eşleşmesi | Üçü eşleşti |
| Glycerln | Glycerin adayı | Aday gösterildi, otomatik kabul edilmedi |
| Glyxrynn | Amaçlanan ad Glycerin | Aday çıkmadı |
| CI 77492, Paraben, Unknown botanical | Eşleşme ve aday yok | Üçü de eşleşmedi |

Sekiz sabit örnekte yanlış otomatik kabul 0. Amaçlanan beş adın üçü otomatik eşleşti. İki OCR hatası otomatik kabul edilmedi. Aday aşamasında, iki OCR örneğinden birinde doğru aday bulundu ve birinde bulunamadı. Üç negatif örnekte yanlış aday 0. Bu sonuçlar kontrollü regresyon setiyle sınırlıdır.

## Bilimsel kaynak planı

- İncelenen ad, eş anlamlı ve işlev kayıtlarını kaynak sürümü, kalıcı bağlantı, erişim tarihi ve inceleme durumu ile ayrı kayıtlar olarak tut. CosIng'i etiket adı ve işlev için değerlendir. Bir adın veritabanında yer almasını ürün güvenliği veya kullanım izni olarak yorumlama. [Avrupa Komisyonu CosIng](https://single-market-economy.ec.europa.eu/sectors/cosmetics/cosmetic-ingredient-database_en)
- SCCS görüşlerini kimlik numarası ve sürümüyle bağla. Yalnızca ilgili madde formu, kullanım biçimi, konsantrasyon ve maruziyet koşullarıyla uyumlu bulguları göster. Bir fonksiyon kaynağını güvenlik kanıtı olarak kullanma. [SCCS görüşleri](https://health.ec.europa.eu/scientific-committees/scientific-committee-consumer-safety-sccs/sccs-opinions_en)
- Kaynak lisansını, çelişen bulguları ve inceleyen kişinin kararını kaydet. Vegan, organik ve doğal ürün iddiaları için bileşen kökeni ve ürün düzeyinde geçerli kanıt aranır.
## Kaynaklı puanlama

`productAssessment` alanı 0–5 arası `score`, `scoredIngredients`, `concerningIngredients` ve `ruleVersion` döndürür. Yeterli veri yoksa `score` değeri `null` olur. Doğrulanmış ad eşleşmelerinin `assessment` alanı puanı, kategoriyi ve kaynaklı etiketleri taşır. OCR adayları ve bilinmeyen adlar ortalamaya katılmaz.

Sürüm 1 katsayıları `ScoringEngine` içinde yer alır. Her ayrı etiket bir kez değerlendirilir. Puan 0–5 sınırında kalır. Ürün puanı benzersiz puanlanmış bileşenlerin iki ondalığa yuvarlanmış aritmetik ortalamasıdır. Belgelenmiş endişeler puandan bağımsız olarak işaretlenir. Açıklamalar ürünün konsantrasyonu veya kullanım riskini tahmin etmez.

İlk incelenen örnekler su, gliserin ve methylisothiazolinone maddeleridir. Kaynak metinlerin tamamı veya değerlendirme tabloları kopyalanmadı. Uygulama kendi kısa açıklamalarını, atıfları ve kullanım koşullarını gösterir. [PubChem CID 962](https://pubchem.ncbi.nlm.nih.gov/compound/962) · [CIR gliserin raporu](https://www.cir-safety.org/sites/default/files/glycer_122014_FR.pdf) · [SCCS görüşü](https://health.ec.europa.eu/publications/methylisothiazolinone-mi-p94-submission-iii-sensitisation-only_en) · [AB 2017/1224](https://eur-lex.europa.eu/eli/reg/2017/1224/oj/eng)

V6, genistein, daidzein, kojik asit, fenoksietanol, pantenol ve tokoferol için kaynaklı veriler ekler. Tekil ECHA kaydı için kaynak belirtilir ve özet uygulamada hazırlanır. [AB 2024/996](https://eur-lex.europa.eu/eli/reg/2024/996/oj/eng) · [SCCS genistein ve daidzein görüşü](https://health.ec.europa.eu/publications/genistein-and-daidzein_en) · [ECHA fenoksietanol kaydı](https://echa.europa.eu/cosmetics-preservatives/-/legislationlist/substance/external/100.004.173) · [Pantenol raporu](https://pubmed.ncbi.nlm.nih.gov/36177798/) · [CIR tokoferol raporu](https://www.cir-safety.org/sites/default/files/tocoph032014FR.pdf)
