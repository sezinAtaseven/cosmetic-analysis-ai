# Flutter V2 tasarımı

## Akışlar

| Ekran | Kullanıcının yaptığı işlem |
|---|---|
| Ana sayfa | Manuel giriş veya etiket tarama yolunu seçer. Yöntem bilgisini açabilir. |
| Etiket tarama | Android ve iOS’ta kamera veya galeri seçer. ML Kit fotoğrafı cihazda işler. Web ve masaüstünde manuel giriş yolu gösterilir. |
| İçerik girişi | Listeyi yazar, yapıştırır veya OCR sonucunu düzenler. Metni kontrol edip isteği başlatır. |
| Analiz sonuçları | Bulunan, eşleşmeyen, geçersiz ve kontrol isteyen adları inceler. Katalog kapsamını ve belirsiz ürün iddialarını görür. |
| Bileşen detayı | Etiket parçası, katalogdaki ad, kaynak referansı ve doğrulama durumunu inceler. |
| Yaklaşık eşleşme | Adayı etiketle karşılaştırır. Bir aday seçerse düzenleme ekranına döner ve kullanıcı yeni analizi başlatabilir. |
| Yöntem bilgisi | Eşleştirme sırasını, veri akışını ve analizin sınırlarını okur. |

Üyelik gerekmez. Ekranlar arasında geri dönülebilir ve sonuçtan düzenlemeye dönüldüğünde metin korunur. Fotoğraflar gönderilmez. Seçilen fotoğraf işletim sisteminin geçici dosya mekanizmasından ML Kit’e aktarılır. Etiket metni analiz başlatıldığında Java servisine gönderilir. Flutter akışı etiket metnini kalıcı olarak kaydetmez.

## Görsel kimlik

Material 3 teması Ivory yüzey, Sage bilgi alanları, Forest birincil eylemler, Dusty Rose hata alanları ve Charcoal metin kullanır. Eylemler, bilgi panelleri, başlıklar ve sonuç kartları aynı biçim kurallarını paylaşır. Durumlar metin ve ikonla açıklanır. Yerleşim geniş ekranda iki sütuna açılır ve dar ekran ya da büyük metinde tek sütuna iner.

## Kullanılabilirlik ve erişilebilirlik

- Sistem durumunun görünürlüğü için OCR ve ağ işlemlerinde açıklamalı ilerleme göstergesi bulunur. Durum ve hata mesajları canlı semantik bölge kullanır.
- Kullanıcı kontrolü için OCR sonucu gönderimden önce açılır. Aday seçimi taslağı değiştirir ve yeni analiz kullanıcının onayıyla başlar.
- Hata önleme için boş ve 10.000 birimi aşan metin istemcide kontrol edilir. Parça sayısı ve geçerli ad kontrolü sunucuda yapılır. İstek sürerken ikinci gönderim engellenir.
- Hata kurtarma için zaman aşımı, bağlantı, geçersiz giriş, sunucu ve yanıt hataları ayrı metinlere sahiptir. Yeniden deneme, mevcut taslağı kullanır.
- Tutarlılık ve tanıma için Material 3 kontrolleri, açıklayıcı düğme adları, semantik başlıklar ve kaynak metinleri kullanılır. Dokunma hedefleri ve klavye odak sırası otomatik testlerle kontrol edilir.
- Kapsam, benzersiz geçerli etiket adlarının kaçının kataloğa bağlandığını gösterir. Benzerlik yalnızca yazım adaylarında gösterilir. Ürün skoru, sağlık sonucu veya kesin vegan, organik ya da doğal iddiası gösterilmez.

## Yapılandırma ve veri

Flutter, Java servis adresini `--dart-define=ANALYSIS_API_URL=...` ile alır. Ayrı kaynaktan sunulan web istemcisi için Java sürecinin `ANALYSIS_WEB_ORIGIN` değişkenine tarayıcıdaki adres ve port girilir. CORS yalnızca bu kaynağın analiz rotasına POST yapmasına izin verir ve kimlik bilgisi kabul etmez.

Sonuçlar bağlı PostgreSQL veritabanından gelir. Testler ve geliştirme veritabanı ayrı tutulur. Flutter katalog yüklemez. Boş katalog durumu arayüzde açıkça gösterilir. Yerel yükleme adımları [analiz kılavuzundadır](ANALYSIS_ENGINE.md).

## Doğrulama kapsamı

Flutter 3.38.9 ile statik analiz ve Web release derlemesi başarılı oldu. Sekiz Flutter testi geçti. Bunlar sözleşme ayrıştırması, hata ve yeniden deneme, OCR metin düzenleme, aday onayı, klavye, %200 metin boyutu, dokunma hedefleri ve kontrast kontrollerini içerir. PostgreSQL 17.11 üzerinde 17 Java testi geçti ve CORS ön isteği için izinli ve reddedilen kaynaklar doğrulandı.

Chrome’da release sürümü, 106 bileşenli geçici PostgreSQL kataloğuna bağlı Java API ile sınandı. Aqua tam eşleşti, Glycerln için Glycerin önerildi ve Unknown XYZ eşleşmedi. Adayı onaylayıp yeniden gönderince iki ad eşleşti. Flutter derlemesi Cupertino ikon ailesi için uyarı verdi ve başarıyla tamamlandı.

Flutter widget testleri mobil OCR arayüzünü test girdisiyle çalıştırır. Fiziksel Android ve iOS cihazlarında kamera, galeri, izin reddi ve işletim sistemi ekran okuyucularıyla uçtan uca kontroller beklemede. Web’de OCR bu aşamanın dışında kaldı.
