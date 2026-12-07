# Cosmetic Analysis geliştirme kuralları

- Yalnızca belirlenen geliştirme aşamasına odaklan. Kapsam dışı işleri ROADMAP.md üzerinden takip et.
- Gereksiz bağımlılık veya dosya ekleme. Çalışan işlevleri gerekçesiz değiştirme.
- Temiz, okunabilir ve sürdürülebilir kod yaz. Yerleşik bileşenleri ve sözleşmeleri koru.
- Yapılan işleri, test sonuçlarını ve doğrulama sınırlarını Türkçe açıkla.
- Her aşamada ilgili testleri çalıştır. Çalıştırılamayan testleri ve nedenlerini kaydet.
- README.md, ROADMAP.md ve CHANGELOG.md dosyalarını ilgili değişikliklerle birlikte güncelle.
- Anlamlı ve profesyonel İngilizce commit mesajları kullan.
- Gizli anahtarları, gerçek kullanıcı verilerini ve yerel veritabanlarını GitHub'a gönderme. Terminal çıktısına ve dokümantasyona hassas değer yazma.
- Push öncesi test sonuçlarını, staged değişiklikleri, izlenen dosyaları ve gönderilecek commit geçmişini güvenlik açısından kontrol et.
- Geçmişteki hassas veri giderilene ve kullanıcı açıkça onay verene kadar push yapma.

## README dil kuralları

- README.md dosyasının tamamını doğal, B1-B2 düzeyinde İngilizce yaz.
- Kısa ve açık cümleler kullan. Teknik terimleri gerektiğinde kullan.
- Abartılı, akademik veya kalıplaşmış tanıtım dilinden ve emojilerden kaçın.
- Tamamlanan özellikleri ve planlanan özellikleri ayrı göster.
- Geliştirme raporlarını Türkçe sun.

## Güncel ürün kapsamı

- Ürün hedefi için docs/PRODUCT_SCOPE.md dosyasını esas al; önceki planlarla çelişirse bu güncel kapsam geçerlidir.
- Yalnızca fotoğraftan OCR, kendi içerik kataloğumuz, çoklu içerik etiketleri, 0–5 puanlama ve ortalama ürün puanı üzerinde çalış.
- Makine öğrenmesi sınıflandırıcısı eğitme veya ücretli API, veri, GPU ve barındırma kullanma.
- Ürün sahibinin istemediği özellikleri ekleme. Her küçük, doğrulanmış geliştirmeyi ayrı commit olarak develop/v2 dalına gönder; master dalını koru. Mevcut testleri koru. Başarısız veya çalıştırılamayan kontrolleri açıkça belirt.
