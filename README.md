# Zikir — iOS zikirmatik

SwiftUI ile yazılmış, çevrimdışı çalışan zikirmatik. Esmâü'l-Hüsnâ, namaz tesbihatı,
sabah–akşam me'sûrâtı, günlere göre vird, ebced hesaplayıcı ve zikir istatistikleri.

## Açmak

```
open Zikir.xcodeproj
```

Xcode'da hedefi seç → `Cmd + R`. Simülatörde çalışır; **titreşimi denemek için gerçek
cihaz gerekir** (simülatörde haptik yoktur).

Gerçek cihaza kurmak için tek gereken imzalama ayarı:
**Signing & Capabilities → Team** alanına kendi Apple ID'ni seç. Bundle kimliği
`com.ozden.zikir` olarak ayarlı; sende çakışırsa değiştir.

- Minimum iOS: **17.0**
- Dış bağımlılık yok, ağ erişimi yok, izin istemiyor.
- Veriler cihazda `Application Support/ZikirVerisi.json` içinde tutulur.

## Zikir çekmenin iki yolu

| Mod | Nasıl |
|---|---|
| **Dokunma** | Ekranın ortasına dokun, sayaç bir artar. |
| **Sürükleme** | Parmağını yukarı kaydır ileri, aşağı kaydır geri sayar. |

Sürükleme modunda parmağınızı kaydırdığınızda tam bir zikir sayılır. Her dokunuş ve kaydırma (flick) hareketi bir kere sayar; sayacın tekrar artması için parmağınızı kaldırıp tekrar kaydırmanız gerekir. Yönler ayarlardan ters çevrilebilir.

Mod, sayaç ekranının altındaki iki simgeli düğmeden anında değiştirilir.

## Titreşim

`Depo/Haptik.swift` içinde CoreHaptics ile yazıldı; her vuruşun **yoğunluğu ve keskinliği**
ayrı ayrı verildiği için beş kademe gerçekten farklı hissedilir. CoreHaptics'i desteklemeyen
cihazlarda `UIFeedbackGenerator` karşılıklarına düşülür.

- **Her vuruş:** kapalı / çok hafif / hafif / orta / güçlü
- **Doruk deseni:** çift vuruş · yükselen · dalga · sistem bildirimi · kapalı
- **Doruk aralığı:** 10 / 33 / 50 / 99 / 100'de bir, ya da kapalı
- **Hedef:** hedefe ulaşınca üç yükselen vuruş + uzayan bir dalga
- **Geri sayım:** daha donuk, yumuşak bir vuruş

Cihazın *Ayarlar → Sesler ve Dokunsal Tepkiler* bölümünde sistem titreşimi kapalıysa
hiçbiri çalışmaz.

## İçerik

| Bölüm | Adet | Kaynak |
|---|---|---|
| Esmâü'l-Hüsnâ | 99 | Tirmizî, Deavât 82 |
| Temel zikirler / tesbihat | 18 | Hadis referansları zikir detayında |
| Sabah – akşam me'sûrâtı | 15 | Ebû Dâvûd Edeb 101, Müslim Zikir 28/54/75, Buhârî Deavât 2/65 |
| Günlere göre vird | 7 gün | İki tür — aşağıya bak |
| Kendi zikirlerin | sınırsız | Sen eklersin |

**Kur'ân âyetlerinin Arapça metni** (Âyetü'l-Kürsî, İhlâs, Felak, Nâs, Âmene'r-Resûlü,
Hasbiyallâh) senin `kuran-not-uygulamasi/data/kuran_arapca.rds` dosyandan, Uthmânî imlâsıyla
alındı — elle yazılmadı.

### Günlere göre vird hakkında

Bu bölüm iki farklı türde içerik barındırıyor ve uygulama ikisini ayırt ederek gösteriyor:

1. **Kaynağı belli olanlar.** Pazartesi–Perşembe'de istiğfar ve salavâtın öne çıkması
   ("Ameller pazartesi ve perşembe günleri arz olunur" — Müslim, Birr 36) ve Cuma günü
   salavâtın çoğaltılması (Ebû Dâvûd, Salât 201).
2. **Gelenekte nakledilen esmâ tertibi.** Bu tablonun kaynaklarda tek bir mutabık dizilişi
   yok; farklı silsileler farklı isimler veriyor. Bu yüzden varsayılan olarak sunuluyor ama
   **tamamen düzenlenebilir** — her güne dilediğin zikri ekleyip çıkarabilir, sırasını
   değiştirebilirsin. Uygulamanın içinde de bu not görünüyor.

## Ebced

`Model/Ebced.swift`, Meşrikî tertibe göre (أبجد هوز حطي كلمن سعفص قرشت ثخذ ضظغ) hesaplar.

Uygulanan kurallar:

- Harekeler, şedde, sükûn, tenvin ve tecvid işaretleri sayılmaz.
- Hemzeli biçimler taşıyıcı harfine iner: `أ إ آ → ا`, `ؤ → و`, `ئ → ي`; müstakil `ء` elif (1).
- Tâ-i merbûta `ة` hâ gibi 5; elif-i maksûre `ى` elif gibi 1.
- Esmâ değerleri **harf-i tarifsiz** kök üzerinden verilir (gelenekteki gibi).
- Lafza-i celâlde (`الله`) baştaki lâmlar ismin kendisinden sayılır: **66**.

Motor, klasik kaynaklarda nakledilen 24 esmâ değeriyle karşılaştırılarak doğrulandı:
Rahmân 298, Rahîm 258, Fettâh 489, Rezzâk 308, Latîf 129, Vedûd 20, Kayyûm 156,
Mü'min 136, Raûf 287, Ehad 13, Âhir 801, Mâlikü'l-Mülk 212,
Zü'l-Celâli ve'l-İkrâm 1100, Ganiyy 1060, Dârr 1001, Müteâlî 551 — hepsi tuttu.

**Ebced sekmesi**, gömülü bir Arapça klavye içerir (sistem klavyende Arapça yüklü olmasa da
çalışır), harf harf dökümü gösterir, aynı değere sahip esmâları listeler ve
"bu sayıyı hedef alan zikir oluştur" ile doğrudan yeni bir zikir açar.

Her esmânın varsayılan hedefi kendi ebced değeridir. Sayaç ekranındaki hedef menüsünden
33 / 99 / 100 / 313 / 500 / 1000 / serbest'e geçebilir, "varsayılana dön" ile geri alabilirsin.

## İstatistik

Bugün · son 7 gün · son 30 gün · toplam, güncel ve en uzun seri; 7/30/90 günlük çubuk grafik
(Swift Charts) ortalama çizgisiyle; en çok çekilen zikirlerin dağılımı; son oturum geçmişi.

Sayaç sıfırlansa da çekilen zikirler istatistikte kalır — sayım, her vuruşta o günün
toplamına işlenir, uygulama kapansa bile kaybolmaz.

## Dosya düzeni

```
Zikir/
├── ZikirApp.swift              uygulama girişi
├── Model/
│   ├── Ebced.swift             ebced motoru (kebîr + sagîr + normalleştirme)
│   ├── Zikir.swift             Zikir, Oturum, GunVirdi, ZikirKategori
│   └── Ayarlar.swift           sayma modu, titreşim şiddeti, doruk deseni
├── Veri/
│   ├── EsmaulHusna.swift       99 isim
│   ├── HazirZikirler.swift     tesbihat + sabah/akşam me'sûrâtı
│   └── GunZikirleri.swift      günlere göre varsayılan vird
├── Depo/
│   ├── ZikirDepo.swift         durum + JSON kalıcılık + istatistik
│   └── Haptik.swift            CoreHaptics desenleri
└── Gorunum/
    ├── KokGorunum.swift        sekmeler
    ├── SayacGorunum.swift      zikirmatik (dokunma + sürükleme)
    ├── ZikirListesiGorunum.swift  liste, seçici, detay
    ├── GunGorunum.swift        günün virdi
    ├── EbcedGorunum.swift      hesaplayıcı + Arapça klavye
    ├── IstatistikGorunum.swift grafikler
    ├── AyarlarGorunum.swift    ayarlar
    ├── YeniZikirGorunum.swift  zikir ekleme / düzenleme
    └── Bilesenler.swift        ortak parçalar
```

Proje `.xcodeproj` dosyası klasik biçimde üretildi (objectVersion 56), Xcode 15 ve 16
ile açılır. Yeni bir Swift dosyası eklersen Xcode'a sürükleyip bırakman yeterli.

## Bilinmesi gerekenler

- Uygulama iOS'un açık/koyu tema ayarını takip eder; ayrı bir tema seçici yok.
- Uygulama simgesi (`Assets.xcassets/AppIcon.appiconset`) boş — 1024×1024 bir PNG koyman
  yeterli, o zamana kadar Xcode varsayılan boş simgeyle derler.
- Kod Xcode'da derlenmedi (bu oturum senin Mac'indeki Xcode'u çalıştıramıyor); sözdizimi ve
  yapı taramasından geçti ama ilk derlemede küçük uyarılar çıkarsa şaşırma.
