import Foundation

// MARK: - Kategori

enum ZikirKategori: String, Codable, CaseIterable, Identifiable, Hashable {
    case temel
    case esma
    case vakit
    case kendi

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .temel: return "Temel Zikirler"
        case .esma:  return "Esmâü'l-Hüsnâ"
        case .vakit: return "Sabah – Akşam"
        case .kendi: return "Kendi Zikirlerim"
        }
    }

    var kisaBaslik: String {
        switch self {
        case .temel: return "Temel"
        case .esma:  return "Esmâ"
        case .vakit: return "Vakit"
        case .kendi: return "Kendim"
        }
    }

    var simge: String {
        switch self {
        case .temel: return "circle.hexagongrid"
        case .esma:  return "sparkles"
        case .vakit: return "sun.horizon"
        case .kendi: return "square.and.pencil"
        }
    }
}

// MARK: - Zikir

struct Zikir: Identifiable, Codable, Hashable {
    /// Yerleşik zikirlerde sabit bir anahtar ("esma-01", "temel-subhanallah"),
    /// kullanıcının eklediklerinde UUID metni. Sabit olması gün atamalarının ve
    /// istatistiklerin uygulama güncellemelerinde bozulmamasını sağlar.
    var id: String
    var arapca: String
    var okunus: String
    var anlam: String
    /// Hedef sayı. 0 ise serbest (hedefsiz) zikir.
    var hedef: Int
    var kategori: ZikirKategori
    /// Ayet / hadis referansı ya da "Gelenek" notu. Boşsa gösterilmez.
    var kaynak: String
    /// Esmâü'l-Hüsnâ sırası (1...99). Diğerlerinde nil.
    var esmaSirasi: Int?
    /// Kullanıcı ekledi mi — silinebilir/düzenlenebilir olduğunu belirtir.
    var kullaniciZikri: Bool
    /// Kısa serbest etiket: "Sabah & Akşam", "Namaz tesbihatı", "Secde tesbihi" gibi.
    var etiket: String

    init(
        id: String,
        arapca: String,
        okunus: String,
        anlam: String,
        hedef: Int,
        kategori: ZikirKategori,
        kaynak: String = "",
        etiket: String = "",
        esmaSirasi: Int? = nil,
        kullaniciZikri: Bool = false
    ) {
        self.id = id
        self.arapca = arapca
        self.okunus = okunus
        self.anlam = anlam
        self.hedef = hedef
        self.kategori = kategori
        self.kaynak = kaynak
        self.etiket = etiket
        self.esmaSirasi = esmaSirasi
        self.kullaniciZikri = kullaniciZikri
    }

    /// Harf-i tarifsiz kök üzerinden ebced-i kebîr değeri.
    var ebced: Int { Ebced.kokKebir(arapca) }

    /// Ebced-i sagîr (kebîr'in 12'ye bölümünden kalan).
    var ebcedSagir: Int {
        let kalan = ebced % 12
        return kalan == 0 ? 12 : kalan
    }

    /// Listelerde ve sayaç başlığında kullanılan kısa ad.
    var baslik: String {
        if let sira = esmaSirasi { return "\(sira). \(okunus)" }
        return okunus
    }

    static func yeni(arapca: String, okunus: String, anlam: String, hedef: Int) -> Zikir {
        Zikir(
            id: UUID().uuidString,
            arapca: arapca,
            okunus: okunus,
            anlam: anlam,
            hedef: hedef,
            kategori: .kendi,
            kullaniciZikri: true
        )
    }
}

// MARK: - Oturum kaydı

/// Bir zikir oturumunda çekilen adet. İstatistikler bunlardan hesaplanır.
struct Oturum: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var zikirID: String
    var zikirAdi: String
    var adet: Int
    var hedef: Int
    var baslangic: Date
    var bitis: Date

    var hedefeUlasti: Bool { hedef > 0 && adet >= hedef }
    var sure: TimeInterval { max(0, bitis.timeIntervalSince(baslangic)) }
}

// MARK: - Gün virdi

/// Haftanın bir gününe atanmış zikirler.
/// `gun` değerleri `Calendar.component(.weekday,...)` ile aynıdır: 1 = Pazar … 7 = Cumartesi.
struct GunVirdi: Identifiable, Codable, Hashable {
    var id: Int { gun }
    var gun: Int
    var zikirIDleri: [String]
    /// Kaynağı belli olan (ayet/hadis) uygulamalar için kısa not.
    var not: String

    static let gunAdlari = [1: "Pazar", 2: "Pazartesi", 3: "Salı", 4: "Çarşamba",
                            5: "Perşembe", 6: "Cuma", 7: "Cumartesi"]

    var gunAdi: String { GunVirdi.gunAdlari[gun] ?? "" }
}
