# Yapılacaklar — Zikir uygulaması

Bu dosya, uygulamanın bundan sonraki yol haritasıdır. Yeni bir oturuma
başlayan (insan ya da yapay zekâ) önce **Çalışma kuralları** ve **Tuzaklar**
bölümlerini okusun; oradaki iki madde bilinmezse veri kaybına yol açan
hatalar tekrar yapılır.

Güncelleme: 8 Eylül 2026.

---

## Şu anki durum

SwiftUI, iOS 17+, dış bağımlılık yok, ağ erişimi yok, izin istemiyor.
Beş sekme: Zikirmatik, Zikirler, Günün Virdi, Ebced, İstatistik.

| Alan | Dosya | Durum |
|------|-------|-------|
| Sayaç (dokunma / sürükleme) | `Gorunum/SayacGorunum.swift` | Bitti |
| Vird programları | `Gorunum/VirdGorunum.swift`, `Veri/Virdler.swift` | Bitti |
| Zen modu (dalgalar, uzun basışla çıkış) | `Gorunum/ZenGorunum.swift` | Bitti |
| Sentezlenen tespih sesi | `Depo/TespihSesi.swift` | Bitti |
| Titreşim motoru | `Depo/Haptik.swift` | Bitti |
| Kalıcılık | `Depo/ZikirDepo.swift` | Bitti (yedekleme yok) |

Son turda eklenenler: zen modu ve su dalgaları, dalgalara bağlı sürekli
titreşim, sürüklemede tekne izi, ses motorunda kip kümeleri + stereo + sekme,
kırpılma düzeltmesi, hoşgörülü çözümleyiciler.

---

## Çalışma kuralları

1. **Bu ortamda derleyici yok.** Claude'un çalıştığı yerde Xcode bulunmuyor;
   değişiklikler yazıldıktan sonra derlenmesi ve cihazda denenmesi
   kullanıcıya kalıyor. Bu yüzden söz dizimi elle kontrol edilmeli
   (parantez/süslü parantez dengesi, switch bütünlüğü) ve yapılan değişiklik
   commit mesajında açıkça anlatılmalı.
2. **Yeni bir `.swift` dosyası eklerken** `Zikir.xcodeproj/project.pbxproj`
   dosyasına **dört yere** elle kayıt gerekiyor: `PBXBuildFile`,
   `PBXFileReference`, ilgili grubun `children` listesi ve
   `PBXSourcesBuildPhase`. (Bu proje Xcode 16'nın otomatik klasör
   eşitlemesini kullanmıyor.) Kimlikler 24 haneli büyük harf onaltılık.
3. **Dil ve üslup:** kod, yorum ve commit mesajları Türkçe; adlandırma
   mevcut düzeni izler (`Gorunum`, `Depo`, `Veri`, `Model`).
4. Titreşim yalnızca **gerçek cihazda** denenebilir, simülatörde yoktur.

## Tuzaklar

- **Ayarlar'a yeni alan eklerken hoşgörülü çözümleyiciye de satır ekle.**
  Swift'in ürettiği çözümleyici, JSON'da olmayan bir alan için varsayılanı
  kullanmaz, hata fırlatır; `ZikirDepo.yukle()` de çözümleme başarısız
  olunca sessizce her şeyi varsayılanlarla başlatır. Yani tek bir yeni ayar,
  kullanıcının bütün verisini (sayaçlar, istatistikler, kendi zikirleri)
  silebilir. Bu yüzden `Ayarlar.init(from:)` (Model/Ayarlar.swift) ve
  `DiskVerisi.init(from:)` (Depo/ZikirDepo.swift) her alanı
  `decodeIfPresent` ile okur. **Yeni alan = bu iki yerden birine bir satır.**
- Kayıt yine de okunamazsa üzerine yazılmadan önce
  `ZikirVerisi-kurtarma.json` olarak bir kenara alınır.
- `TitresimSiddeti` gibi enum'lara yeni case eklerken `Model/Ayarlar.swift`
  ve `Depo/Haptik.swift` içindeki bütün `switch`'ler güncellenmeli.

---

## Sıradaki işler

### 1. Otomatik zikir modu (metronom)

Kullanıcı elle çekmez; uygulama belirlenen tempoda ses ve titreşimle zikri
sürer, sayaç kendiliğinden ilerler. Gözü kapalı, karanlıkta, araçta ya da
toplu zikirde ritim tutmak için. Zen modunun doğal tamamlayıcısı.

**Kapsam**

- Tempo: dakikada ~20–180 arası ayarlanabilir; kullanıcı kendi ritmini
  vurarak da belirleyebilsin (tap-tempo).
- İsteğe bağlı **kademeli hızlanma**: baştaki tempodan hedef tempoya yavaşça
  çıkış (tekke usulü zikrin doğal seyri).
- İsteğe bağlı **nefes modu**: bir zikir bir nefes (~6–10/dk); zen modundaki
  halka nefesle birlikte büyüyüp küçülsün.
- Ses ve titreşim ayrı ayrı açılıp kapanabilsin (camide yalnız titreşim,
  araçta yalnız ses).
- Hedefe varınca dursun; virdde bir sonraki adıma geçsin (adımlar arasında
  kısa duraklama ve farklı bir işaret sesi).

**Teknik notlar — bunlar bilinmezse iş yanlış yapılır**

- **`Timer` kullanma.** Ritim gözle görülür biçimde kayar. Sesi
  `AVAudioPlayerNode.scheduleBuffer(at: AVAudioTime(sampleTime:))` ile örnek
  hassasiyetinde ileriye zamanla ve birkaç vuruşu önceden sıraya koy.
- Titreşimi de tek tek tetikleme: birden çok olayı `relativeTime` ile tek bir
  `CHHapticPattern` içine koyup ileriye zamanla, ya da döngülü
  `CHHapticAdvancedPatternPlayer` kullan.
- **Arka planda titreşim çalışmaz.** CoreHaptics yalnızca uygulama önplandayken
  çalar. Ritmi kilit ekranında sürdürmek istiyorsan `UIBackgroundModes: audio`
  ve `AVAudioSession` kategorisi `.playback` gerekir; o zaman ses devam eder,
  titreşim durur. Bu sınırı kullanıcıya açıkça söyle.
- Ses kategorisi şu an `.ambient` (sessiz moddayken susar). Metronom modunda
  `.playback` gerekebilir ama o zaman sessiz modda da çalar — ayara bağla.
- Sayaç kendiliğinden ilerlediği için istatistiğe "gerçekten çekilmemiş" zikir
  yazma riski var: hedefte ve uzun süre etkileşim olmayınca (ör. 20 dk)
  otomatik dursun.

**Nerede:** yeni `Gorunum/OtomatikGorunum.swift` + `Depo/Ritim.swift`.
`TespihSesi` ve `Haptik`'e "ileriye zamanlanmış çalma" API'si eklenecek.

---

### 2. Namaz tesbihatı virdi — bitti (8 Eylül 2026)

`Veri/Virdler.swift` içine `tesbihat` virdi eklendi ve vird listesinde ilk
sıraya kondu. Dört bölüm, sekiz adım, toplam 106 zikir: selâm sonrası
(3 istiğfar + "Allâhümme ente's-selâm" + salavât) → Âyetü'l-Kürsî →
33 · 33 · 33 → yüzü tamamlayan tevhid. Adımlar `zikirID` ile mevcut
zikirlere bağlı, yani istatistikler tek yerde birikiyor. Ekran değişikliği
gerekmedi.

---

### 3. Yedekleme ve dışa aktarma — bitti (8 Eylül 2026)

Ayarlar → Veri bölümüne iki düğme eklendi: **Yedeği dışa aktar** (bütün veri
tarih damgalı tek bir JSON dosyasına yazılıp sistem paylaşım sayfasıyla
gönderilir) ve **Yedekten geri yükle** (dosya seçici → özet → onay).

Geri yüklemede iki seçenek var:
- **Birleştir** — hiçbir şey silinmez; sayaç ve gün kayıtlarında aynı
  anahtarda *büyük olan* alınır (aynı yedeği iki kez yüklemek sayıyı
  şişirmesin diye), oturumlar kimliğe göre tekilleştirilir, favoriler ve
  tamamlanan vird günleri birleştirilir. Ayarlar, seçili zikir ve günün
  virdleri bu cihazınki kalır.
- **Üzerine yaz** — her şey yedekteki hâliyle değiştirilir.

Yedek dosyasının biçimi uygulamanın kendi kayıt dosyasıyla birebir aynı;
`ZikirVerisi-kurtarma.json` da doğrudan geri yüklenebilir.

Kalan: CloudKit ile cihazlar arası eşitleme (ayrı iş).

---

### 4. Apple Watch uygulaması

Bu uygulama için en güçlü ekleme: Digital Crown fiziksel bir tespih gibi
çalışır, bilekte haptik zaten var, sayaç ve vird mantığı hazır.

- Yeni watchOS hedefi; `digitalCrownRotation` ile sayım.
- Titreşim: `WKInterfaceDevice.current().play(.click)`.
- iPhone ile eşitleme: `WatchConnectivity`.
- **Ayrı bir proje büyüklüğünde**, diğer maddelerle karıştırma.

---

### 5. Sabah – akşam ezkârı (rehberli akış)

"Vakit" kategorisi var ama rehberli bir program değil. Me'sûr sabah–akşam
zikirlerini kaynak künyeleriyle (âyet/hadis) sıralı vird hâline getir.
Klasördeki "öğrenme" niyetine en çok bu hizmet eder.

---

### 6. Esmâü'l-Hüsnâ detay sayfaları

99 isim ve ebced hesabı hazır; eksik olan içerik: anlam, geçtiği âyet, kısa
klasik izah, ismin gün karşılığı. `Veri/EsmaulHusna.swift`'e alan eklenip
listeden detaya geçiş konur.

---

### 7. Kilit ekranı sayacı ve hatırlatıcılar

- ActivityKit ile Live Activity: kilit ekranından sayaç ve vird ilerlemesi.
- `UNUserNotificationCenter` ile kullanıcının kendi seçtiği saatlerde
  hatırlatma (konum gerekmez, izin yükü hafif).

---

## Şimdilik yapılmayacaklar

**Namaz vakti ve kıble.** Gerekçe (yeniden tartışılmasın diye yazıldı):

1. Her ikisi de herkesin telefonunda muadili bulunan, güvenin yerleşik olduğu
   özellikler; bu alanda Diyanet'in kendi uygulamasıyla yarışmak anlamsız.
2. Doğru yapmanın maliyeti yüksek: konum izni, hesaplama yöntemi seçimi
   (Diyanet'in konvansiyonu saf astronomik hesapla birebir tutmaz), yüksek
   enlem kuralları, yaz saati, arka planda yenileme, bildirim, widget.
3. Hata maliyeti asimetrik: tık sesinin tonu yanlışsa kimse zarar görmez,
   vakit bir dakika kayarsa insan ibadetinde yanılır.
4. Uygulamanın kimliğini sulandırır. Şu anki güçlü yanı "en düşünülmüş zikir
   uygulaması" olması; vakit eklenince "bir tane daha çok amaçlı İslami
   uygulama" olur.

İlerde istenirse yolu şu: vakti kendin hesaplama, resmî kaynaktan al ya da
kullanıcı kendi saatlerini girsin — ve bunu "vakit uygulaması" diye değil,
"sabah ezkârını vaktine bağlama" diye konumlandır.

---

## Ses ve titreşim motorları hakkında kısa notlar

**`Depo/TespihSesi.swift`** — ses dosyası yok, her tık sentezleniyor.
Parametreler 0…1 aralığında: perde, tokluk (gövdenin miktarı), ton (gövdenin
rengi: uyumlu ↔ uyumsuz kısmi tonlar), doku (tek nota ↔ kümelenmiş kipler +
uydu kipleri), uzunluk, ses seviyesi. Üretim ana iş parçacığının dışında ve
**aynı anda tek üretim** çalışır; yeni istek gelince eldeki iş iptal edilir
ve sentez döngüsü iptali gerçekten yoklar (yoksa istekler yığılıp önizleme
dakikalarca geride kalıyordu — bu hata bir kez yapıldı).

**`Depo/Haptik.swift`** — vuruş gücü üç yerden geliyor: düşük keskinlik,
sürekli gövde katmanları ve arka arkaya pekiştirme darbeleri; üst
kademelerde iOS'un kendi darbesi de desenin üstüne biniyor. Bundan sonrası
donanımın tavanı. Ayrıca zen modundaki dalgalar için sürekli titreşim var:
döngülü bir `hapticContinuous` olayının yoğunluğu, çalarken
`hapticIntensityControl` dinamik parametresiyle sürülüyor.
