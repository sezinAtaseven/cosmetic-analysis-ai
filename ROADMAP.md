# Cosmetic Analysis 3.0 yol haritası

## V3 — 27 Aralık 2026

Mevcut geliştirme aşaması kapatıldı. Gerçek ambalaj ve cihaz kontrolleri sonraki değerlendirmeye bırakıldı.

- Tamamlandı — Etiket bölümü ayırma, düzenleme ve öneri onayı. Web için merkez kırpma, döndürme ve OCR güveni.
- Tamamlandı — V10 ile kanıt düzeyi ve kayıt tarihi, dört kategori, dağılım grafiği, filtreler ve kaynak bağlantıları.
- Sırada — Gerçek ambalajlarda kullanıcı testi, mobil kamera doğrulaması ve işaretsiz reklam satırlarının ölçümü. Başlık veya sınır işareti yoksa metni kullanıcı kontrol eder.
- Sırada — CLP ve kozmetik eklerinin güncellik kontrolü, koşullu düşük endişe kanıtlarının genişletilmesi. Eski puan API uyumluluğu için tutulur.

## Cosmetic Analysis 2.0 yol haritası

| Aşama | Kapsam | Tamamlanma ölçütü |
|---|---|---|
| 1. Hazırlık | Geliştirme dalı, dokümantasyon, Git temizliği ve JWT yapılandırması | Yerel veri korunur, yapılandırma kontrolleri geçer ve değişiklikler yerel commit'e alınır. |
| 2. Güvenlik ve test temeli | Şifreli yerel yedek ve ayrı kopyada geçmiş temizliği tamamlandı. API sözleşmesi, tarama geçmişi ve oturum yönetimi çalışmaları sürüyor. | Dolu tarama geçmişi regresyonu giderilir. GitHub senkronizasyonu ayrı onayla yürütülür. |
| 3. Analiz motoru | Kaynak ve sürüm bilgili katalog, açıklanabilir eşleşme ve doğrulama gerektiren adaylar | Etiket ve OCR örnekleriyle doğruluk ölçülür. Bilinmeyen içerikler için kesin güvenlik iddiası üretilmez. |
| 4. UI/UX | Flutter korunarak tarama, düzeltme, sonuç, hata kurtarma ve erişilebilirlik akışları yeniden tasarlanır. | Kullanılabilirlik, ekran okuyucu, klavye, kontrast ve metin ölçekleme kontrolleri yapılır. |
| 5. Backend ve veri geçişi | Java/Spring Boot, PostgreSQL ve sürümlü şema geçişleri | API sözleşmesi, veri bütünlüğü ve geri dönüş provası doğrulanır. Flutter yeni API'ye yapılandırma üzerinden bağlanır. |

Her aşamada ilgili testler çalıştırılır, README ve değişiklik günlüğü güncellenir, gözden geçirilen değişiklikler anlamlı commit'lere alınır. GitHub senkronizasyonu, geçmişteki hassas veri sorunu giderildikten ve kullanıcı push için onay verdikten sonra yapılır.

## Yerel geçmiş temizliği

Şifreli yedek ve iki temiz dal doğrulandı. SQLite dosyaları, eski JWT anahtarı ve anahtarı içeren Python önbellekleri temiz geçmişten çıkarıldı. Özgün çalışma kopyası korundu. GitHub senkronizasyonundan önce uzak referanslar yeniden kontrol edilmeli ve eski anahtarı kullanmış dağıtımlar varsa rotasyon durumu doğrulanmalı.

## GitHub senkronizasyonu

GitHub senkronizasyonu 6 Aralık 2026'da tamamlandı. Önceki uzak `master` SHA'sı eşleşti. Proje sahibi, eski JWT anahtarını kullanan aktif dağıtım bulunmadığını doğruladı. `master` SHA kontrollü lease ile güncellendi. `develop/v2` normal gönderimle yayımlandı ve upstream bağlantısı kuruldu. İki dalın ucu GitHub'dan alınan temiz klonda doğrulandı.

Dolu tarama geçmişindeki Pydantic v2 uyumsuzluğu bilinen açık sorundur. Tarama geçmişi sözleşmesi ve regresyon testleri Java/Spring Boot geçişinde ele alınacak.

## V2 Java backend temeli

Java 17, Spring Boot ve Maven Wrapper ile ayrı backend projesi oluşturuldu. Sağlık endpoint’i, ortak HTTP hata yanıtı, ortam değişkenli yapılandırma ve JUnit testleri bu temelin kapsamındadır. Katmanlar ve modül sınırları [mimari belgede](docs/ARCHITECTURE.md) açıklanır.

PostgreSQL bağlantısı, Spring Data JPA ve Flyway entegrasyonu eklendi. Altı tablo, ilk iki migration, repository sorguları ve eski JSON katalogları için aktarım planı [veritabanı belgesinde](docs/DATABASE.md) yer alır.

Java analiz motoru ve üyelik gerektirmeyen `POST /api/v1/analysis` hazır. Eski JSON kataloğu tekrar çalıştırılabilir komutla yükleniyor. Ayrıştırma, eşleştirme, veri kapsamı ve kaynak sınırları [analiz belgesinde](docs/ANALYSIS_ENGINE.md) açıklanır.

Sonraki aşamalar bilimsel kaynakların incelenmesi, eşleşmeyen katalog kayıtlarının çözülmesi ve Spring Security ile kimlik doğrulamasını kapsar. Flutter Mobile ve Flutter Web, Java REST sözleşmesini kullanıyor. Manuel giriş, mobil OCR düzeltme, kaynak detayı ve aday doğrulama akışları hazır. Fiziksel cihazla kamera, galeri ve ekran okuyucu kontrolleri bekliyor. Web’de manuel giriş kullanılıyor. [Arayüz kılavuzu](docs/UI_UX.md)

Windows yerel geliştirme başlangıcı `start-dev.ps1` ile tek komuta alındı. Betik PostgreSQL kataloğunu, API sağlığını, analiz isteğini ve Flutter Web adresini denetler. [Başlatma kılavuzu](README.md#start-v2-on-windows)

## Planlanan yayınlama seçenekleri

| Alan | Değerlendirilecek seçenek |
|---|---|
| Web istemcisi | Flutter Web derlemesinin Cloudflare Pages üzerinde yayınlanması |
| Backend | Spring Boot servisinin Render üzerinde çalıştırılması |
| Veritabanı | PostgreSQL için Neon kullanılması |
| Otomasyon | GitHub Actions ile test, derleme ve yayın akışları |

Bu seçeneklerin seçimi ve kurulumları V2 yayınlama planında değerlendirilecek.

## Güncel V2 ürün planı (önceki kapsamı günceller)

Ürün sahibi tarafından belirlenen kapsam [PRODUCT_SCOPE.md](docs/PRODUCT_SCOPE.md) belgesindedir. Hesap, ürün önerisi, vegan/organik/doğal değerlendirme ve diğer kapsam dışı geliştirmeler bu planın parçası değildir. Mevcut işlevler izinsiz silinmez.

1. Kaynakları ve kullanım koşulları doğrulanmış kendi bileşen kataloğumuzu ve çoklu etiket şemasını kur.
   - AB sözlüğünün 30.418 numaralı girdisi için tekrar çalıştırılabilir aktarım ve kaynak takibi eklendi. Kanıt gerektiren alias, açıklama ve bilimsel etiket derlemesi devam ediyor.
   - Koku alerjeni ve etiket bildirim bilgileri AB 2023/1545 ekinden kimlik çelişkileri elenerek aktarılır.
   - 1 Eylül 2025 tarihli CLP Ek VI sürümü, kimliği doğrulanabilen maddeler için tehlike kanıtı sağlar. Sürüm güncellemeleri ve doldurulmamış etiketlerin kanıt incelemesi devam ediyor.
2. Mobil OCR doğruluğunu iyileştir ve ücretsiz web OCR akışını geliştir.
   - Web fotoğraf seçimi, tarayıcıda Tesseract.js, kontrast düzenleme ve metin doğrulama akışı eklendi. Sentetik düşük kontrast örneğinde 5 bileşenin 4'ü doğrudan okundu. CI kodu için katalog doğrulama adayı üretildi. Fiziksel cihaz ve gerçek ambalaj örnekleriyle daha geniş ölçüm bekliyor.
3. Java kural tabanlı 0–5 puanlamasını ve ürün ortalamasını geliştir; bilinmeyen içerikleri ayrı tut.
   - İlk kural sürümü, tekil ortalama ve kısmi değerlendirme göstergesi hazır. Tarihsel formül işlevleri ayrı kanıt türünde kaydedilir ve yalnızca desteklenen işlevler mevcut puan kurallarını kullanır.
4. API ve Flutter sonuç ekranını etiketler ve puanlarla birleştir.
   - API ve Flutter puanı, grupları, kaynakları ve kullanım koşullarını gösteriyor.
5. Uçtan uca akışı ve regresyonları JUnit, Flutter testleri, Cucumber ve Playwright ile doğrula.

Bütçe 0 TL. Sınıflandırıcı model eğitimi kapsam dışıdır. Küçük, test edilmiş ve belgelenmiş değişiklikler ayrı commit'lerle develop/v2 dalına gönderilir. Bu plan kaydı, uygulama özelliklerinin tamamlandığı anlamına gelmez.
