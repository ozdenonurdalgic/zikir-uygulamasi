# Global Talimatlar (Token Tasarrufu)

Bu proje iki ayrı Anthropic hesabından paylaşılıyor (bkz. GIT_ISBIRLIGI.md).
Bu dosya hesap bağımsız — hangi hesap/oturum bu klasörde çalışırsa çalışsın otomatik yüklenir.

## Oturuma başlarken
- Önce: `git log --oneline -15 && git status && git diff --stat` — tam `git diff` değil (büyük değişiklikte binlerce satır); gerekirse yalnız ilgili dosyanın diff'ini aç.
- OKUBENI.md güncel olmayabilir (elle güncellenmiyor) — gerçek/güncel durum için git log'a güven.

## Token tasarrufu kuralları
1. **Minimum okuma**: Tam dosya okumadan önce grep/ara ile ilgili kısmı bul, sadece onu oku. Az önce başarıyla düzenlediğin dosyayı doğrulamak için tekrar okuma — Edit/Write zaten hata verirdi.
2. **Toplu değişiklikte script**: 3'ten fazla benzer değişiklik veya büyük/tekrarlı bir düzenleme gerekiyorsa, tam öncesi/sonrası metni sohbete yapıştırmak yerine küçük bir Python/sed betiği yazıp çalıştır.
3. **Kısa yorum/doküman**: Kod içi yorumlar tek satırlık "neden" ile sınırlı kalsın. Detaylı gerekçe commit mesajına veya ilgili proje dokümanına gitsin. OKUBENI.md'yi her değişiklikte güncelleme — sadece kalıcı, kullanıcıya görünür ürün davranışı değiştiğinde dokun.
4. **Tek teşhis sinyali**: Bir şey beklendiği gibi çalışmıyorsa, art arda tahmin/deneme yapmak yerine tek bir ekran veya log teşhis satırı ekle, gerçek sayıları oku, ona göre düzelt (`taniTanisi` örneğindeki gibi).
5. **İlk hatayı paylaş**: Xcode art arda çok hata veriyorsa sadece İLK hatayı ilet — kalanı çoğunlukla ondan kaynaklanıyor.
6. **Kısa cevap**: Sohbet cevabı en fazla ~15 satır. Sonuç + tablo + tek satır gerekçe. Uzun anlatım commit mesajına ya da proje dokümanına gider, sohbete değil. Kullanıcı "detay ver" demedikçe genişletme.
7. **Derleme ortama göre**: Bulut/Cowork'ta Swift derleyicisi yok — orada parantez dengesi ve dikkatli tip kontrolüyle doğrula, commit mesajına "derlenmedi" yaz. Terminalde (kullanıcının Mac'i, Claude Code) derleyebilirsin: kural 8'i kullan, hatayı kendin oku ve düzelt.
8. **Derleme kullanicinin Mac'inde, terminalden**: `bash derle.sh` (depo kokunde) projeyi derler, telefona ("Akşam") yukler ve calistirir; ekrana YALNIZ ilk hatayi basar. Xcode acik tutulmasin — acikken diske yazilan dosyalarin uzerine kendi bellegindeki eski hali geri yaziliyor (bugune kadar 3 kez oldu).

9. **Gürültülü işi alt ajana ver**: Uzun log, test çıktısı, doküman tarama gibi işleri alt ajanda (subagent) yap; ana konuşmaya yalnız özet dönsün.
10. **Medya pahalı**: Görüntü/video yalnız gerçekten gerektiğinde oku. Mümkünse sayısal günlük iste (CSV, tek teşhis satırı) — ekran kaydı en pahalısı.

## Kullanıcıya söyle — yalnız onun yapabildikleri

Slash komutlarını sen çalıştıramazsın. Doğru anda, **cevabın sonunda tek satırla** öner:

| Durum | Söyle |
|---|---|
| Bir iş bitti, konu değişiyor | "Yeni işe geçmeden `/clear` (önce istersen `/rename <ad>`)." |
| Rutin düzenleme / derle-düzelt döngüsü, Opus açık | "Bu iş için `/model` → Sonnet yeter." |
| Zor teşhis ya da mimari karar, Sonnet açık | "Bu teşhis için `/model` → Opus öneririm." |
| Basit iş, yüksek efor seviyesi | "`/effort` ile düşür, düşünme tokeni boşa gidiyor." |
| Birden çok dosyaya dokunacak büyük değişiklik | "Önce plan modu: `Shift+Tab`." |
| Bağlam dolmaya yakın | "`/compact <neyi koru>` ya da yeni oturum." |
| Bir saatten uzun aradan sonra büyük oturuma dönüldü | "Önbellek soğudu; bu iş yeni oturumda daha ucuz." |

Aynı hatırlatmayı aynı oturumda tekrarlama; kullanıcı geçerse ısrar etme.

## ModelCevirici — isim çakışması (iki kez yaşandı)

`ModelCevirici` 1000 satırı geçti ve iki hesap aynı anda yazıyor. İki farklı iş
iki kez aynı adı aldı; ikisi de derlemeyi durdurdu.

| Ad | İşi | Çağıran |
|---|---|---|
| `oturumuBirak()` | ARKit oturumunu bırakır (kamera + LiDAR kapanır) | `modeliUret()`, fotogrametriden önce |
| `serbestBirak()` | Modeli çıpadan çözer (sabitlemeyi kaldırır) | "Serbest bırak" düğmesi |

**Bu ikisini tek ada döndürmeyin.** Derleyici durmasa bile yanlışını çağırmak
fotogrametriyi kamera açıkken başlatır — günlerce uğraşılan çökme tam olarak oydu.

Aynı dosyaya yazmadan önce `git pull`; bir fonksiyon eklemeden önce
`grep -n "func <ad>" Duzlemler.swift`.

## Kütüphane listesi — navigasyon (iki kez geri döndü)

`KutuphaneEkrani` ana ekrandan **push edilmiş** bir hedef. İçinde tanımlanan
`.navigationDestination(for:)` kaydı düşüyor; parçaya basınca hiçbir şey
olmadan listeye dönülüyor. Kullanıcının gördüğü hata tam olarak budur.

**Doğrusu görünüm tabanlı bağlantı:**
```swift
NavigationLink { ParcaDetay(grup: grup) } label: { ParcaSatiri(grup: grup) }
```
`NavigationLink(value:)` + `navigationDestination` bu ekranda KULLANILMAYACAK.

## Diğer hesaba not
Bu dosyayı gören her oturum (hangi hesaptan olursa olsun) bu kurallara uysun. Kural değişmesi gerekiyorsa bu dosyayı güncelle ve commit mesajında neden değiştiğini belirt.
