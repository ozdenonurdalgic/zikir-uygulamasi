import Foundation

/// Ebced (hesâb-ı cümel) hesaplama motoru.
///
/// Kullanılan diziliş **Meşrikî (doğu) tertibi**dir:
/// أبجد هوز حطي كلمن سعفص قرشت ثخذ ضظغ
///
/// Motorun doğruluğu klasik kaynaklarda nakledilen esmâ değerleriyle
/// karşılaştırılarak ayarlanmıştır: Rahmân 298, Rahîm 258, Fettâh 489,
/// Rezzâk 308, Latîf 129, Vedûd 20, Kayyûm 156, Allah 66,
/// Zü'l-Celâli ve'l-İkrâm 1100.
enum Ebced {

    // MARK: - Harf tablosu (ebced-i kebîr)

    static let kebirTablosu: [Character: Int] = [
        "ا": 1,    "ب": 2,    "ج": 3,    "د": 4,
        "ه": 5,    "و": 6,    "ز": 7,    "ح": 8,
        "ط": 9,    "ي": 10,   "ك": 20,   "ل": 30,
        "م": 40,   "ن": 50,   "س": 60,   "ع": 70,
        "ف": 80,   "ص": 90,   "ق": 100,  "ر": 200,
        "ش": 300,  "ت": 400,  "ث": 500,  "خ": 600,
        "ذ": 700,  "ض": 800,  "ظ": 900,  "غ": 1000
    ]

    /// Yazımda farklı görünen ama ebcedde taşıyıcı harfi üzerinden sayılan biçimler.
    ///
    /// Uygulanan kurallar (klasik hesapta en yaygın olanlar):
    /// - Hemzeli biçimler taşıyıcısına indirgenir: أ إ آ ٱ → ا, ؤ → و, ئ → ي
    ///   (bu yüzden مؤمن = 40+6+40+50 = 136)
    /// - Müstakil hemze ء elif sayılır (1) → رءوف = 287
    /// - Tâ-i merbûta ة, hâ gibi 5 sayılır
    /// - Elif-i maksûre ى elif sayılır (1) → مصطفى = 220
    /// - Şedde tekrar saydırmaz, harekeler tamamen yok sayılır
    static let normalizasyon: [Character: Character] = [
        "أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا", "ء": "ا",
        "ؤ": "و", "ئ": "ي", "ى": "ا", "ة": "ه",
        "ک": "ك", "ی": "ي", "ۀ": "ه", "ە": "ه"
    ]

    /// Harekeler, şedde, sükûn, tenvin, tecvid işaretleri — hepsi atılır.
    private static let atilacakSkalerler: Set<UInt32> = {
        var kume = Set<UInt32>()
        for deger in 0x064B...0x065F { kume.insert(UInt32(deger)) }   // harekeler, tenvin, şedde
        kume.insert(0x0670)                                           // hançer elif
        for deger in 0x06D6...0x06ED { kume.insert(UInt32(deger)) }   // durak / tecvid
        kume.insert(0x0640)                                           // tatvil (ـ)
        for deger in [0x200C, 0x200D, 0x200E, 0x200F, 0xFEFF] { kume.insert(UInt32(deger)) }
        return kume
    }()

    /// Başındaki "ال" harf-i tarif sayılmayan kelimeler.
    /// Lafza-i celâlde lâmlar ismin kendisindendir: الله = 1+30+30+5 = 66.
    private static let tarifIstisnalari: Set<String> = ["الله", "اللهم", "اللهي"]

    // MARK: - Normalleştirme

    /// Arapça metni ebced hesabına uygun hâle getirir.
    ///
    /// Skaler skaler ilerler; Swift'te "رَ" gibi harf+hareke birleşimleri tek bir
    /// `Character` olarak gruplandığı için karakter bazlı tarama harekeli metinlerde
    /// harfi tamamen düşürürdü.
    static func normalize(_ metin: String) -> String {
        var sonuc = ""
        for skaler in metin.unicodeScalars {
            if atilacakSkalerler.contains(skaler.value) { continue }
            let karakter = Character(skaler)
            let hedef = normalizasyon[karakter] ?? karakter
            if kebirTablosu[hedef] != nil { sonuc.append(hedef) }
        }
        return sonuc
    }

    /// Harf-i tarifi (ال) baştan atar: "الرحمن" → "رحمن"
    ///
    /// Esmâ-i hüsnânın gelenekte nakledilen ebced değerleri harf-i tarifsiz köke
    /// göre verilir (Rahmân 298, Fettâh 489 gibi). Lafza-i celâl istisnadır.
    static func harfiTarifiAt(_ metin: String) -> String {
        let temiz = normalize(metin)
        if tarifIstisnalari.contains(temiz) { return temiz }
        if temiz.hasPrefix("ال"), temiz.count > 3 { return String(temiz.dropFirst(2)) }
        return temiz
    }

    // MARK: - Hesap

    /// Büyük ebced (ebced-i kebîr) değeri — metnin tamamı üzerinden.
    static func kebir(_ metin: String) -> Int {
        normalize(metin).reduce(0) { $0 + (kebirTablosu[$1] ?? 0) }
    }

    /// Küçük ebced (ebced-i sagîr): kebîr'in 12'ye bölümünden kalan, 0 çıkarsa 12.
    static func sagir(_ metin: String) -> Int {
        let kalan = kebir(metin) % 12
        return kalan == 0 ? 12 : kalan
    }

    /// Harf-i tarifsiz kök üzerinden büyük ebced. Esmâ için kullanılan değer.
    static func kokKebir(_ metin: String) -> Int {
        harfiTarifiAt(metin).reduce(0) { $0 + (kebirTablosu[$1] ?? 0) }
    }

    // MARK: - Döküm

    struct HarfDegeri: Identifiable, Hashable {
        /// Kelimedeki sıra. UUID yerine sıra kullanılır ki her yeniden çizimde
        /// kimlik değişip SwiftUI listeyi baştan kurmasın.
        let id: Int
        let harf: Character
        let deger: Int
    }

    /// Harf harf döküm — hesaplayıcı ekranında gösterilir.
    static func dokum(_ metin: String, harfiTarifsiz: Bool = false) -> [HarfDegeri] {
        let kaynak = harfiTarifsiz ? harfiTarifiAt(metin) : normalize(metin)
        return kaynak.enumerated().map { sira, harf in
            HarfDegeri(id: sira, harf: harf, deger: kebirTablosu[harf] ?? 0)
        }
    }

    /// Metin, hesaba girebilecek en az bir Arapça harf içeriyor mu?
    static func gecerliMi(_ metin: String) -> Bool { !normalize(metin).isEmpty }

    /// Metinde harf-i tarif var mı — hesaplayıcıda iki değeri de göstermek için.
    static func harfiTarifVar(_ metin: String) -> Bool {
        harfiTarifiAt(metin) != normalize(metin)
    }
}
