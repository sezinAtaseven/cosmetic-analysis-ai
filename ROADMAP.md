# Cosmetic Analysis 2.0 yol haritası

| Aşama | Kapsam | Tamamlanma ölçütü |
|---|---|---|
| 1. Hazırlık | Geliştirme dalı, dokümantasyon, Git temizliği ve JWT yapılandırması | Yerel veri korunur, yapılandırma kontrolleri geçer ve değişiklikler yerel commit'e alınır. |
| 2. Güvenlik ve test temeli | Şifreli yerel yedek ve ayrı kopyada geçmiş temizliği tamamlandı. API sözleşmesi, tarama geçmişi ve oturum yönetimi çalışmaları sürüyor. | Dolu tarama geçmişi regresyonu giderilir. GitHub senkronizasyonu ayrı onayla yürütülür. |
| 3. Analiz motoru | Kaynak ve sürüm bilgili katalog, güven düzeyi, açıklanabilir eşleşme ve puanlama | Etiket ve OCR örnekleriyle doğruluk ölçülür. Bilinmeyen içerikler için kesin güvenlik iddiası üretilmez. |
| 4. UI/UX | Flutter korunarak tarama, düzeltme, sonuç, hata kurtarma ve erişilebilirlik akışları yeniden tasarlanır. | Kullanılabilirlik, ekran okuyucu, klavye, kontrast ve metin ölçekleme kontrolleri yapılır. |
| 5. Backend ve veri geçişi | Java/Spring Boot, PostgreSQL ve sürümlü şema geçişleri | API sözleşmesi, veri bütünlüğü ve geri dönüş provası doğrulanır. Flutter yeni API'ye yapılandırma üzerinden bağlanır. |

Her aşamada ilgili testler çalıştırılır, README ve değişiklik günlüğü güncellenir, gözden geçirilen değişiklikler anlamlı commit'lere alınır. GitHub senkronizasyonu, geçmişteki hassas veri sorunu giderildikten ve kullanıcı push için onay verdikten sonra yapılır.

## Yerel geçmiş temizliği

Şifreli yedek ve iki temiz dal doğrulandı. SQLite dosyaları, eski JWT anahtarı ve anahtarı içeren Python önbellekleri temiz geçmişten çıkarıldı. Özgün çalışma kopyası korundu. GitHub senkronizasyonundan önce uzak referanslar yeniden kontrol edilmeli ve eski anahtarı kullanmış dağıtımlar varsa rotasyon durumu doğrulanmalı.
