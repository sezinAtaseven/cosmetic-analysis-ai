# Teknik inceleme özeti

İnceleme FastAPI ve Flutter kaynak kodunu, bağımlılıkları, platform ayarlarını, JSON kataloglarını, SQLite şemasını ve test dosyalarını kapsadı. Kaynak, salt okunur şema sorguları ve bellekte çalıştırılan analiz örnekleri incelendi. Tam uygulama ve cihaz testleri kapsam dışındaydı.

| Öncelik | Durum | Bulgu |
|---|---|---|
| Kritik | Hazırlık aşamasında kaynak ve Git indeksi düzeltildi | JWT imzalama anahtarı kaynak koddaydı. Yerel veritabanı Git'te izleniyordu. Önceki commit'ler için geçmiş temizliği ve kullanılmış anahtarlar için rotasyon ayrı işlerdir. |
| Yüksek | Doğrulandı | Pydantic v2 ile eski ORM yapılandırması, kayıt içeren tarama geçmişini bozuyor. Flutter geçmiş hatasını boş listeye dönüştürüyor. |
| Yüksek | Doğrulandı | Satır sonu ayrıştırması bazı bileşenleri kaybediyor. Eşleşmeyen ve boş ayrıştırılan girdilere kesin vegan sonucu verilebiliyor. Puan ve katalog sınıflandırmaları için kaynak izlenebilirliği eksik. |
| Yüksek | Doğrulandı | Flutter'ın normal tarama akışı ürün kategorisini API'ye taşımıyor. Alternatifler profil alerjenlerine göre elenmiyor. |
| Yüksek | Doğrulandı | İstemcinin sabit HTTP adresi, SharedPreferences token saklama ve merkezi oturum süresi yönetiminin eksikliği sürüyor. |
| Orta | Doğrulandı | CORS tekrarlı ve geniş kapsamlı. Profil girdileri ve geçmiş sayfalaması için sınırlar eksik. SQLite şema geçişleri sürümlü değil. |
| Orta | Doğrulandı | Backend testleri ve CI görünmüyor. Flutter açılış testinde Riverpod kapsamı eksik. iOS kamera ve fotoğraf izin açıklamaları tamamlanmalı. |
| Orta | Ölçüm gerekli | Hesap değişiminde geçmiş önbelleği, Android cihazda HTTP erişimi, kontrast, klavye odağı ve büyük metin davranışı cihaz testleriyle doğrulanmalı. |

Analiz, OCR metnini katalogla tam, kısmi ve yaklaşık eşleştirir. Genel puan, cilt tipi düzeltmelerinden sonraki bileşen puanlarının ortalamasıdır. Yüzdeler formül miktarını temsil etmez. Bilimsel kaynakların, eşleşme güveninin ve bilinmeyen içeriklerin sonuçlarda görünmesi V2 kapsamındadır.

Java/Spring Boot geçişinde HTTP ve JSON sözleşmeleri, sıralama ve yuvarlama davranışları ile eski parola özetleri için geçiş stratejisi test edilmelidir. Flutter ekranları ve mobil OCR akışı korunabilir. PostgreSQL'e geçiş, sürümlü migration ve geri dönüş provasıyla yapılmalıdır.

## Git geçmişindeki hassas veri için ayrı plan

1. Eski imzalama anahtarını kullanmış dağıtımlarda anahtarı yenile ve mevcut token'ları geçersiz kıl. Veritabanının gerçek veri içerip içermediğini ve kimlerin erişebildiğini yetkili ortamda belirle. İnceleme çıktısında değerleri gösterme.
2. Kullanıcı onayıyla, erişimi kısıtlı ayrı bir kopyada etkilenen dal ve etiketleri tespit et. Yerel verinin güvenli yedeğini al ve uzak kopyalar, fork'lar, PR referansları ve otomasyon önbellekleri için kapsamı belirle.
3. Kullanıcı onayıyla ayrı kopyada `git filter-repo` ile veritabanı ve yan dosyalarının geçmişteki kopyalarını ayıkla. Kaynak dosyalardaki eski imzalama değerlerini yalnızca yerel ve korunan bir eşleme ile temizle. Gönderilecek geçmişi hassas değerleri yazdırmadan tara ve temiz kopyada testleri çalıştır.
4. Uzak referansları güncelleme işlemini ayrıca planla ve açık onay al. GitHub'da kalan erişilebilir referanslar için gerektiğinde destekle görüş. Ekip üyelerinin temiz geçmişten yeniden klonlamasını ve eski dalları geri göndermemesini koordine et.

Bu plan hazırlık aşamasında uygulanmaz. GitHub'a gönderim için geçmiş temizliği ve kullanıcı onayı gerekir.
