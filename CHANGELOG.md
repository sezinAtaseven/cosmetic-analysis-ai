# Değişiklik günlüğü

## 3.0 — 27 Aralık 2026

- İngilizce README proje geçmişi, gerçek Chrome görüntüleri, kurulum ve doğrulama adımlarıyla güncellendi.

- Başlıktan önceki metin ve tanınan talimat bölümleri ayrılır. Harf sırası ve bazı OCR rakam hataları için öneriler onay bekler.
- Web OCR merkez kırpma ve çeyrek tur döndürmeyi destekler. Genel OCR güveni ve yazım benzerliği ayrı gösterilir.
- Flyway V10 kanıt düzeyini, yerel kayıt tarihini ve endişe kategorisini ekler. Gliserin ve Butylphenyl Methylpropional için kaynaklı kayıtlar eklendi.
- Flutter giriş ve sonuç ekranları yenilendi. V3 sonuçlarında eski sayısal puan yerine renkli dağılım, açıklamalar, filtre ve bağlantılar kullanılır.

- Sentetik Chrome ölçümünde altı koşulda tam okunan ad sayısı 21/36’dan 31/36’ya çıktı. Aynı görüntüler ayar için de kullanıldı. Beş hata CI/Cl karışıklığıydı. Gerçek ambalaj ve fiziksel mobil cihaz henüz ölçülmedi.

### Yerel doğrulama

- İzole PostgreSQL 17 ile Maven doğrulaması 27/27, Flutter 11/11 ve Chrome 4/4 geçti. Flutter analizinde değiştirilen modül ve testler temiz. Web derlemesinde CupertinoIcons yazı tipi uyarısı var.
- İlk paketlemede çalışan V2 JAR dosyası kilitlendi. V2 paketi önceki commit üzerinden geri oluşturuldu. Sonrasında iki API de sağlık ve katalog sorgularına yanıt verdi.
- Mobil görünüm Chrome’da 390 × 844 boyutunda denendi. Fiziksel cihaz ve gerçek ürün fotoğrafı bulunmadığından bu kontroller bekliyor.

## V2

- AB CLP Ek VI tehlike kanıtları tekil CAS ve EC kimlik eşleşmeleriyle bağlandı. Madde tehlike etiketleri görünür, bu kayıtlar tek başına ürün puanını değiştirmez.

- AB 2023/1545 ekindeki kaynaklı koku alerjeni ve bildirim eşiği bilgileri toplu aktarıldı.

- Tarihsel AB formül işlevleri ve CAS/EC kimlikleri toplu aktarıldı. Analiz ekranı puanlanan ve toplam benzersiz içerik sayılarını ve kısmi değerlendirmeyi gösteriyor.

- Altı madde için daha kaynaklı etiket ve kullanım koşulu eklendi. Birden fazla dilde yazılan su etiketi eş anlamlı olarak tanınır. SCCS endokrin endişeleri, AB kullanım sınırları ve formül işlevleri kendi kaynaklarıyla gösterilir.

- Açıklanabilir Java puanlama kuralları, ilk kaynaklı değerlendirmeler ve Flutter puan ekranı eklendi. Ürün puanı kanıtı olan benzersiz bileşenlerin ortalamasıdır. Ciddi endişeler ayrıca gösterilir. Cucumber puanlama senaryoları eklendi.

- Flutter Web'e tarayıcıda ücretsiz Tesseract.js ile fotoğraftan metin okuma ve kontrast düzenleme eklendi. Mobil OCR daha büyük görüntüyü koruyor. Playwright manuel analiz ve sentetik etiket fotoğrafı akışlarını sınar.

- 30.418 resmî AB bileşen adı girdisinin tekrar çalıştırılabilir aktarımı ve Flyway V4 ile çoklu etiket, kaynak ve kanıt şeması eklendi. Windows başlatıcısı sözlüğü ilk kullanımda içe aktarıyor.

- Güncel V2 ürün kapsamı belgelendi: ücretsiz OCR, kendi içerik kataloğu, çoklu etiketler, kural tabanlı 0–5 puanlama ve ürün ortalaması. Makine öğrenmesi sınıflandırıcısı ve kapsam dışı özellikler planlanmıyor. Bu değişiklik yalnızca dokümantasyonu kapsar.

- Windows için `start-dev.ps1` eklendi. Başlatıcı PostgreSQL kataloğunu, Spring Boot sağlık yanıtını, CORS yapılandırmasını ve örnek analiz isteğini kontrol ederek Flutter Web'i açıyor. Yerel veritabanı kimlik bilgisi Windows hesabına bağlı şifrelemeyle saklanabiliyor.

- Flutter Material 3 arayüzü Java analiz API’sine bağlandı. Üyeliksiz manuel giriş, mobil etiket tarama, OCR düzeltme, sonuç, kaynak detayı ve aday doğrulama ekranları eklendi.
- Web için manuel giriş, yapılandırılabilir API adresi ve analiz rotasına özel CORS ayarı eklendi. Klavye, büyük metin ve temel erişilebilirlik kontrolleri widget testlerine alındı.

- Üyelik gerektirmeyen Java analiz API'si eklendi. Tam ad ve takma ad eşleşmeleri, kullanıcı doğrulaması gerektiren OCR adayları, kapsam ve katalog kaynak bilgileri döndürülüyor.
- Flyway V3 ve tekrar çalıştırılabilir katalog aktarımı eklendi. Eski veri doğrulanmamış olarak işaretleniyor ve çözülemeyen ürün bileşenleri ayrı raporlanıyor.
- Ayrıştırma, eşleştirme, yanlış hassasiyet bildirimi, istek sınırları ve gerçek PostgreSQL aktarımı için regresyon testleri eklendi.

- Java backend'e PostgreSQL, Spring Data JPA ve Flyway eklendi. Altı tablo için iki migration, JPA eşlemeleri ve gerçek PostgreSQL repository testleri hazırlandı.
- Veritabanı ilişkileri, veri minimizasyonu ve eski JSON kataloglarının aktarım planı belgelendi. README sade İngilizceye çevrildi ve dil kuralları AGENTS.md dosyasına eklendi.

- V2 için Java 17, Spring Boot 4.2.0 ve Maven Wrapper tabanlı `backend-java` projesi eklendi. Sağlık endpoint’i, ortak Problem Details yanıtları ve ortam değişkenli yapılandırma hazırlandı.
- Sağlık endpoint’i ve hata yanıtları için JUnit HTTP entegrasyon testleri ve V2 mimari belgesi eklendi.

- Cosmetic Analysis 2.0 yol haritası, geliştirme kuralları ve teknik inceleme özeti eklendi.
- README güncellendi. Mevcut teknoloji yığını, yerel kurulum ve V2 hedefleri ayrıldı.
- JWT imzalama anahtarı zorunlu ortam değişkenine taşındı. Örnek ortam dosyasına boş yapılandırma alanı eklendi.
- Yerel SQLite veritabanı, Python önbellekleri ve makineye özel editör ayarı Git takibinden çıkarıldı. Yerel kopyalar korundu.

- Erişimi kısıtlı, şifreli ve geri çözülebilir yerel Git ve SQLite yedekleri doğrulandı.
- Ayrı kopyada Git geçmişinden SQLite dosyaları, eski JWT anahtarı ve derlenmiş Python önbellekleri ayıklandı. Temiz master ve develop/v2 dalları yerelde doğrulandı.
- Geçici SQLite ile kimlik doğrulama, anahtar rotasyonu, profil ve analiz regresyonları çalıştırıldı. Dolu tarama geçmişindeki mevcut Pydantic uyumsuzluğu yeniden üretildi.

- GitHub'daki master ucu kontrol edildi. Önceki uzak SHA ve aktif dağıtımlarda kullanılan JWT anahtarı doğrulanamadığından senkronizasyon beklemeye alındı.
- V2 için Flutter Web, Cloudflare Pages, Spring Boot, Render, PostgreSQL, Neon ve GitHub Actions planlanan yayınlama seçenekleri olarak belgelendi.
- Uzak master SHA'sı önceki kayıtla eşleşti ve proje sahibi aktif dağıtım bulunmadığını doğruladı. Temiz master SHA kontrollü lease ile güncellendi. develop/v2 yayımlandı, upstream kuruldu ve iki dal temiz klonda doğrulandı.
