# Cosmetic Analysis 2.0 — Güncel ürün kapsamı

## Kullanıcı akışı

1. Kullanıcı kozmetik ambalajındaki içerik listesinin fotoğrafını çeker.
2. Ücretsiz OCR ve uygun görüntü ön işleme ile metin çıkarılır. Mevcut metin düzeltme ve manuel giriş akışı korunur.
3. Metin ayrıştırılır; bileşenler kendi PostgreSQL kataloğumuzdan sorgulanır.
4. Her bileşenin belgelenmiş özellikleri birden çok etiketle gösterilir.
5. Puanlanabilen bileşenler için 0–5 arası puan ve bunların aritmetik ortalaması gösterilir.

## Katalog ve etiketler

Kendi kataloğumuz tutulur. Başka bir uygulamanın hazır puanlama sistemi kullanılmaz. Standart INCI adları etiketleri tanımak için kullanılabilir. Kaynakların kullanım ve yeniden dağıtım koşulları doğrulanır. Katalog kapsamı doğrulanmış kayıtlarla büyütülür; sayı hedefi uğruna kayıt uydurulmaz.

Olumlu özellikler: nemlendirici, nem tutucu, yumuşatıcı, bariyer destekleyici, antioksidan ve yatıştırıcı.

Olumsuz veya dikkat gerektiren özellikler: belgelenmiş endokrin sistem endişesi, kanserojenlik endişesi, potansiyel alerjen, tahriş, toksikolojik endişe, tahriş potansiyeli olan yüzey aktif maddeler ve ilgili mevzuat kısıtlamaları. Tehlike sınıflandırması ürünün gerçek kullanım riski ile aynı değildir. Kanıt düzeyi ve geçerli kullanım koşulları korunur.

Nötr ve işlevsel özellikler: çözücü, taşıyıcı, emülgatör, kıvam düzenleyici, koruyucu, pH düzenleyici ve renklendirici. İşlev etiketi tek başına zararlı veya yararlı olduğu anlamına gelmez.

Her etiket kaynak, inceleme durumu, kanıt ve varsa kullanım koşulları ile ilişkilendirilir. Kaynağı olmayan sağlık iddiaları doğrulanmış kabul edilmez.

## Puanlama

- Nötr bileşenlerin puanı 0'dır.
- Olumlu özellikler 0–5 ölçeğinde puan kazandırır; belgelenmiş olumsuz özellikler puanı azaltabilir. Sonuç 0'ın altına veya 5'in üstüne çıkmaz.
- Nötr ve olumsuz bileşenler aynı puanı alabilse de etiketleri farklıdır.
- Kesin katsayılar geliştirme aşamasında sürümlü ve açıklanabilir bir kural setinde tanımlanır. Eski kaynaksız puanlar doğrulanmış kabul edilmez.
- Yetersiz veri ve doğrulanmamış isim adayları puanlanmaz; nötr olarak kabul edilmez.
- Ürün puanı, puanlanabilen benzersiz bileşenlerin aritmetik ortalamasıdır. Puanlanabilen bileşen yoksa puan gösterilmez. Veri kapsamı ayrıca belirtilir.
- Ciddi bilimsel endişeler ortalamadan bağımsız olarak gösterilir.
- Puan, uygulamaya özgü içerik değerlendirmesidir; tıbbi değerlendirme veya ürün güvenliği garantisi değildir.

## Teknoloji ve maliyet

Java/Spring Boot, PostgreSQL, Flutter ve mevcut ücretsiz mobil OCR korunur. Web OCR için ücretsiz açık kaynak çözüm kullanılır. Katalog sorguları ve kural tabanlı Java puanlaması kullanılır; yeni sınıflandırıcı model eğitilmez. Ücretli API, GPU, veri seti veya barındırma kullanılmaz.

## Kapsam ve kabul

Yeni hesap, alternatif ürün önerisi, vegan/organik/doğal analiz veya başka bağımsız özellik eklenmez. Uygulama, fotoğraftan doğru metin çıkarmalı, doğrulanmış katalog etiketlerini bulmalı, 0–5 puanları ve doğru ortalamayı göstermelidir. Eksik veriler ve OCR hataları anlaşılır biçimde ele alınmalıdır.

Mevcut JUnit ve Flutter testleri korunur. Son akış Cucumber ve Playwright ile de sınanır. Her küçük geliştirme ayrı commit'te, develop/v2 dalında ilerler. README doğal B1–B2 İngilizce kalır. Bu belge bir gereksinim kaydıdır; uygulamanın veya testlerin tamamlandığı iddiası değildir.
