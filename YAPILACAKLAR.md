# Yapılacaklar — Zikir uygulaması

Bu dosya, uygulamanın bundan sonraki yol haritasıdır. Yeni bir oturuma
başlayan (insan ya da yapay zekâ) önce **Çalışma kuralları** ve **Tuzaklar**
bölümlerini okusun; oradaki iki madde bilinmezse veri kaybına yol açan
hatalar tekrar yapılır.

Güncelleme: 8 Eylül 2026.

---

## Şu anki durum

SwiftUI, iOS 17+, dış bağımlılık yok, ağ erişimi yok, izin istemiyor.
Beş sekme: Tesbih, Zikirler, Vird, Hedeflerim, İstatistik.

| Alan | Dosya | Durum |
|------|-------|-------|
| Sayaç (dokunma / sürükleme) | `Gorunum/SayacGorunum.swift` | Bitti |
| Vird programları | `Gorunum/VirdGorunum.swift`, `Veri/Virdler.swift` | Bitti |
| Zen modu (dalgalar, uzun basışla çıkış) | `Gorunum/ZenGorunum.swift` | Bitti |
| Sentezlenen tespih sesi | `Depo/TespihSesi.swift` | Bitti |
| Titreşim motoru | `Depo/Haptik.swift` | Bitti |
| Kalıcılık | `Depo/ZikirDepo.swift` | Bitti (yedekleme yok) |
| Esmâ detayları (âyet + gün) | `Veri/EsmaBilgi.swift` | Bitti |
| Hatırlatmalar | `Depo/Hatirlatmalar.swift` | Bitti |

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

### 1. Otomatik zikir modu (metronom) — bitti (8 Eylül 2026)

Zikirmatik'in araç çubuğundaki metronom düğmesi `Gorunum/OtomatikGorunum.swift`
ekranını tam ekran açar; ritmi `Depo/Ritim.swift` sürer. Kişi elle çekmez:
seçili zikir belirlenen tempoda kendiliğinden ilerler, ses ve titreşim vuruşu
verir.

Yapılanlar:
- Tempo 20–200 vuruş/dakika, kaydırıcıyla ya da **ekrana ritmi vurarak**
  (son dokunuşların ortalaması alınır).
- **Kademeli hızlanma**: başlangıç temposundan varış temposuna, verilen süre
  içinde doğrusal geçiş.
- Ses ve titreşim ayrı anahtarlar (camide yalnız titreşim, araçta yalnız ses).
  Elle çekerken kullanılan `sesAcik`tan bağımsızdır.
- Hedefe varınca durur; 45 dakika sonra güvenlik freniyle kendiliğinden durur;
  uygulama arka plana geçerse durur.
- Zamanlama `Timer` ile değil, her vuruşun vaktini bir öncekine ekleyen
  `DispatchSourceTimer` ile: kayma birikmiyor.

Vird ekranıyla bütünleşme — bitti (8 Eylül 2026). Vird ekranının araç
çubuğundaki metronom düğmesi `OtomatikGorunum(kaynak: .vird)` açar; zen
ekranıyla aynı `ZenKaynagi` kullanılır. Adım dolunca ritim **durmaz**, bir
sonraki adıma geçip sürer; yalnızca virdin tamamı bitince durur. Ekranda
okunan adımın metni ve "adım 3/18" göstergesi durur.

Kalanlar (isteğe bağlı):
- Arka planda ses ile sürmek: `INFOPLIST_KEY_UIBackgroundModes = audio` ve
  `AVAudioSession` kategorisinin `.playback`e alınması gerekir. O zaman ses
  kilit ekranında sürer ama titreşim yine durur (CoreHaptics arka planda
  çalmaz) ve sessiz moddayken de ses çıkar — ayara bağlanmalı.
- Nefes modu (bir zikir bir nefes) ve zen modundaki halkanın nefesle
  büyüyüp küçülmesi.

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

### 5. Sabah – akşam ezkârı (rehberli akış) — bitti (8 Eylül 2026)

`Veri/Virdler.swift` içine iki vird eklendi: **Sabah Ezkârı** (141 zikir) ve
**Akşam Ezkârı** (142). Beş bölüm: Kur'ân (Âyetü'l-Kürsî + üç kul) → güne /
akşama girerken (asbahnâ / emseynâ + seyyidü'l-istiğfâr) → sığınma →
rızâ ve âfiyet → tesbih ve tevhid; akşamda kapanışta Âmene'r-Resûlü.

Adımların Arapça metinleri elle yazılmadı: `HazirZikirler.vakit` içindeki
mevcut kayıtlardan üretildi, `zikirID` ile de onlara bağlandı — yani metin
tek yerde duruyor ve istatistikler aynı zikirde birikiyor. Yeni zikir
eklenmedi, ekran değişikliği gerekmedi.

---

### 6. Esmâü'l-Hüsnâ detay sayfaları — bitti (8 Eylül 2026)

Ayrı bir ekran açılmadı: gezinme zaten `ZikirDetayGorunum`'a kuruluydu, ona
esmâya özel iki bölüm eklendi (`zikir.esmaSirasi` doluysa görünür).

**Kur'ân'da.** İsmin kaç âyette geçtiği ve en fazla üç örnek âyet, meali ile.
Veri `Veri/EsmaBilgi.swift`'te duruyor ve **elle yazılmadı**: kullanıcının
kendi `kuran_arapca.rds` dosyasında kelime kelime aranarak üretildi, meal de
kendi `mealler/tr.diyanet.txt` dosyasından alındı. Üretici betik
`arac/esma_ayetleri_uret.py` — girdiler yerindeyse yeniden çalıştırılabilir.

Aramanın incelikleri (hepsi betiğin başında yazılı): Uthmânî imlâda uzun "â"
çoğu yerde küçük elifle (U+0670) yazılır ve bu işaret bazen modern imlâdaki
elifin yerini tutar (السلام), bazen tutmaz (الرحمن) — bu yüzden metnin iki
sadeleştirmesi üretilip ikisi de arandı. Sonu yâ ile biten isimlerde bu yâ
Uthmânî imlâda düşer (ٱلْمُتَعَالِ, بَاقٍ). Tenvin elifi düşürülmüş biçim de
arandı (حَسِيبًا → حسيب). Elif-i maksûre yâ'ya **çevrilmedi**; çevrilince
"علىٰ" edatı "العلي" ismiyle karışıp 651 yanlış eşleşme veriyor.

Yöntem, klasik olarak bilinen sayıları tutturuyor: Rahmân 57, Kayyûm 3,
Samed 1, Zü'l-Celâli ve'l-İkrâm 2, Mâlikü'l-Mülk 1. Yirmi bir isim Kur'ân'da
bu kalıpla hiç geçmiyor (Kâbıd, Hâfıd, Râfi', Bâis, Mümît, Mukaddim,
Muahhir, Dârr, Nâfi', Sabûr…); ekranda bu da açıkça yazılıyor.

**Gün.** İsim haftanın hangi gününün virdindeyse orada görünür. Tablo
düzenlenebilir olduğu için sabit yazılmadı, `depo.gunVirdleri`'nden okunuyor.

Bilerek yapılmayan: **kısa klasik izah**. Doksan dokuz isim için tefsir/şerh
metnini modelin kendi hâfızasından yazmak, kaynağı gösterilemeyen ve sessizce
yanlış olabilecek dinî içerik üretmek demekti. Onun yerine ismin Kur'ân'daki
kendi bağlamı (âyet + meal) kondu. İzah istenirse güvenilen bir metin
(Gazzâlî'nin *el-Maksadü'l-esnâ*'sı gibi) girdi olarak verilip aynı üretim
düzeniyle eklenebilir.

Kalan (isteğe bağlı): ismin geçtiği âyetin **Arapça metnini** de göstermek —
veri hazır, yalnızca dosyaya eklenip ekrana konması gerekir.

---

### 7. Hatırlatıcılar — bitti (8 Eylül 2026) · kilit ekranı sayacı — açık

**Hatırlatıcılar bitti.** Ayarlar → Hatırlatmalar. Her hatırlatma bir saat,
gün kümesi (boş küme = her gün), tür (vird / hedefler / belirli bir zikir /
serbest) ve isteğe bağlı kendi metnidir. `Model/Hatirlatici.swift`,
`Depo/Hatirlatmalar.swift`, `Gorunum/HatirlaticilarGorunum.swift`.

Bilerek böyle olan üç şey:

1. **Metin sabittir.** iOS ileri tarihli bir bildirimin metnini
   *zamanlanırken* alır, çalarken hesaplatmaz. "Günlük hedefine 40 kaldı"
   yazılamaz — yazılsaydı bildirim çaldığında çoktan yanlış olurdu. Doğru
   yolu ayrı bir bildirim servis uzantısı hedefi açmaktır, o da ayrı iş.
2. **Vird bitince susmaz.** Tekrarlayan takvim tetikleyicisinin tek bir günü
   atlanamıyor; "bugün bitirdiysen sus" için her gün yeniden kurmak gerekir,
   uygulama o gün hiç açılmazsa o da yapılamaz.
3. **64 sınırı.** iOS aynı anda en fazla 64 bekleyen bildirim tutar; her
   hatırlatıcı seçili her gün için bir kayıt açar (her gün seçiliyse tek
   kayıt). 60'ta duruluyor ve kurulamayan varsa ekranda söyleniyor.

İzin yalnızca ilk hatırlatma kurulurken isteniyor; kurmayan hiç sorulmuyor.
Bildirimler uygulama öne geldiğinde yeniden kuruluyor (izin iOS ayarlarından
değişmiş olabilir).

**Kilit ekranı sayacı (Live Activity) hâlâ açık.** ActivityKit ayrı bir
widget uzantısı hedefi ister; bu proje `project.pbxproj`'u elle yazdığı için
yeni bir hedefi elle eklemek riskli. Bunu Xcode'da "File → New → Target →
Widget Extension" ile açmak, sonra kodu yazmak daha doğru.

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

---

## 8 Eylül 2026 · ikinci tur

Bitenler:
- **Vird sekmesi.** "Günün Virdi" sekmesi yerini `VirdlerGorunum`'a bıraktı:
  bütün vird programları listeleniyor, günün virdi altında bir bölüm.
  Bir virde dokunmak onu aktif yapıp kaldığı yerden açıyor.
- **Zen virdlerde de çalışıyor.** `ZenGorunum(kaynak:)` ile: `.zikir` seçili
  zikri, `.vird` aktif virdin bulunulan adımını sayıyor. Adım dolunca zende
  düğme olmadığı için bir sonrakine kendiliğinden geçiyor.
- **Metronom zen havasına büründü.** Sade zemin, her vuruşta ortadan yayılan
  su halkaları, gizlenen kontrol paneli, basılı tutarak çıkış.
- **Dalga motoru ortak dosyaya alındı** (`Gorunum/DalgaAlani.swift`): zen ve
  otomatik zikir aynı motoru kullanıyor.
- Uygulama adı **Tesbih**, Hakkında sayfası, metin taşmaları ve favori
  yıldızının yeri (bkz. önceki commitler).

Sırada kalanlar: kilit ekranı sayacı (Live Activity) ve Apple Watch.
Esmâ detayları, hatırlatıcılar ve otomatik zikrin virdlerle çalışması bitti.

### Hedeflerim sekmesi — bitti (8 Eylül 2026)

Düzenli çekilmek istenen zikirler klasörler hâlinde tutuluyor. Her hedef bir
zikir + adet + dönem (günlük / haftalık / aylık / yıllık). Aynı zikir birden
çok kez eklenebilir. `Model/Hedef.swift` + `Gorunum/HedeflerGorunum.swift`.

**Ayrı sayaç tutulmuyor:** ilerleme, zaten kaydedilen günlük toplamlardan
(`gunlukler`) dönemin takvim sınırları içinde toplanarak hesaplanıyor
(`ZikirDepo.donemToplami`). Böylece zikri nereden çekersen çek — sayaç, vird,
zen, otomatik — hedefe işliyor.

Sekme sayısı beşi geçmesin diye **Ebced hesabı sekmeden alındı**, Zikirler
ekranının araç çubuğuna kondu (iPhone'da altıncı sekme "Daha fazla"
listesine düşüyor ve gömülü kalıyordu).

Sırada: kilit ekranı sayacı, Apple Watch. (Hatırlatıcı ve esmâ detayları
bitti; hedef bildiriminde sayı yazılamıyor — gerekçesi 7. maddede.)

---

## 14 Eylül 2026 · ses ve metin turu

Bitenler:

**Kısa sureler.** Murattal okunuşu iki dakikanın altında kalan 27 sûre
(`Veri/Sureler.swift`, yeni `.sure` kategorisi). Seçim elle yapılmadı: harf
sayısı kullanıcının kendi `kuran_arapca.rds` dosyasından sayılıp Kur'ân'ın
tamamı ~27 saat kabul edilerek süreye çevrildi (~3,35 harf/sn). Üretici:
`arac/sure_uret.py`.

**Tam okunuş ve meal.** `Zikir` modeline `okunusTam` ve `meal` alanları
eklendi; üçü de kullanıcının kendi `tr.transliteration.txt` ve
`tr.diyanet.txt` dosyalarından üretildi. Âyetü'l-Kürsî'nin eksik olan
okunuşu böyle geldi.

**ZikirMetni bileşeni** (`Gorunum/Bilesenler.swift`). Arapça + okunuş + meal
tek `ScrollView` içinde, birlikte kayıyor. Sığmazsa önce punto üç metnin
toplam uzunluğuna göre küçülüyor, yetmezse blok kaydırılıyor. Sayaç, vird,
zen ve otomatik ekranların dördü de buna geçti.

**Stok sesler** (`Depo/StokSes.swift`, `Zikir/Sesler/`). Dokuz vuruş sesi +
yağmur. Sentez motoru artık listenin en altında "Kendi sesini kur" seçeneği;
ayarları ancak o seçilince açılıyor. Sesler `arac/ses_uret.py` ile çevrimdışı
üretildi: davullarda gerçek Bessel kip oranları + vuruş anındaki perde
düşüşü, tel çalgılarda Karplus-Strong (kanunda üç telin akort farkı),
tespihte kip sentezi + tanenin sekmesi.

**Zen fon sesi.** Sol üstteki düğmeden seçilir, seviyesi oradan ayarlanır,
ekrandan çıkınca susar.

Sırada:
- Bu turun tamamının **Android'e taşınması** (iOS'ta yapıldı, Android'de
  henüz yok).
- Ses dosyaları sentetiktir. Kullanıcı kendi tespihini kaydederse
  `Zikir/Sesler/` içindeki dosyayı aynı adla değiştirmek yeterli — klasör
  referansı olduğu için proje dosyasına dokunmak gerekmiyor.
- Kilit ekranı sayacı ve Apple Watch: kullanıcı "gerek yok" dedi, kapandı.

---

## 15 Eylül 2026 · çark modu

`Gorunum/CarkGorunum.swift`. Fare tekerleğine **çok yakından** bakılıyor:
silindir ekranı boydan boya kaplar, kaburgalar yatay çizgiler hâlinde görünür
ve çark döndükçe yukarı-aşağı akar.

**Neden kaburgalar üstte ve altta sıklaşıyor.** Kaburgalar silindirin çevresine
eşit açılarla dizilidir; yandan bakınca her biri ekranda `y = R·sin(açı)`
noktasına düşer. Ortada sinüsün eğimi en büyüktür, aralar açılır; kenara doğru
eğim sıfıra iner ve çizgiler birbirine yaklaşıp kaybolur. Silindiri silindir
gibi gösteren şey bu sıkışmadır — eşit aralıklı çizilseydi düz bir tarak gibi
dururdu. Parlaklık ve kalınlık da `cos(açı)` ile söner.

**Fizik.** İki ayrı sürtünme: viskoz (`1,1·ω`) hızlıyken çok frenler ama çarkı
matematiksel olarak hiç durdurmaz; kuru (`0,9·sign(ω)`) hızdan bağımsız sabit
frendir ve çarkı gerçekten durduran odur. Hafif savuruş ≈8 diş (1,4 sn), sert
≈38 diş (2,3 sn), var gücüyle ≈83 diş (2,9 sn). Hız 1 rad/sn altına inince
Parmak değince hız %18'e düşer.

**Diş kuyusu.** Çıtçıtın yayı her zaman iter: tork `-12·sin(33·açı)`, kuyu
dipleri tam diş ortalarında, kaçış hızı `2·√(12/33)` ≈ 1,2 rad/sn. Çark
hızlıyken tümsekleri atalet sayesinde aşar (ortalama etkisi sıfır, yalnızca
dişten dişe hafif bir nabız verir), yavaşlayınca bir kuyuya düşer. Önceki
sürümde "hız şu eşiğin altına inince yay devreye girsin" vardı; çark eşiği
geçtiği anda ele geçirildiği için duruş yapay hissettiriyordu. Kuyuya
düşerken hıza bağlı ek sönüm (gres) devreye girer — bu olmadan sönüm oranı
0,03 çıkıyor ve çark kuyuda saniyelerce salınıyor; 9 birim eklenince 0,25
oluyor, bir iki salınımda oturuyor.

**Titreşim.** Kademe çarkın hızından gelir, kullanıcının seçtiği şiddetten
değil: yavaşken en üst kademe (`sarsıcı`), hızlandıkça iner. Hem gerçekçi
(çıtçıt hızlanınca ayrı darbeler uğultuya dönüşür) hem de gerekli — saniyede
onlarca tam güç darbe motoru boğuyor. Titreşim ayarı kapalıysa hiç çalınmaz.
Titreşimin en sık aralığı da hıza bağlı: yavaşken 10 ms, hızlıyken 55 ms.

**Basınç.** SwiftUI'nin `DragGesture`'ı basınç vermediği için dokunma UIKit'e
indi (`BasincliAlan`). Basınç iki yoldan ölçülür: 3D Touch varsa
`UITouch.force` (yalnızca iPhone 6s–XS'te gerçek kuvvet sensörü vardı),
yoksa `majorRadius` — parmak bastırıldıkça yayılır, temas elipsi büyür.
İkisi de yoksa 0,5 kabul edilir ve hızı yalnızca savuruş belirler.

**Sayım.** Ayrı bir anahtar yok; sayaç ve zen ekranlarıyla aynı
`suruklemeCoklu` ayarı yönetiyor. Kapalıyken (varsayılan) her hamle bir zikir:
parmak kalkmadan ne kadar sürüklenirse sürüklensin sayı bir artar, savuruşun
hızı ve gücü yalnızca çarkın ne kadar döneceğini belirler. Açıkken geçen her
diş sayılır. Sayılmayan dişler yine de hafifçe hissettirilir — çarkın dokusu
odur — ama sayılan zikrin vuruşuyla karışmasın diye kısık.

Giriş: sayaç ve vird ekranlarının araç çubuğundaki dişli düğmesi.
