import Foundation

// MARK: - Kategori

enum ZikirKategori: String, Codable, CaseIterable, Identifiable, Hashable {
    case temel
    case esma
    case vakit
    case sure
    case kendi

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .temel: return "Temel Zikirler"
        case .esma:  return "Esmâü'l-Hüsnâ"
        case .vakit: return "Sabah – Akşam"
        case .sure:  return "Kısa Sureler"
        case .kendi: return "Kendi Zikirlerim"
        }
    }

    var kisaBaslik: String {
        switch self {
        case .temel: return "Temel"
        case .esma:  return "Esmâ"
        case .vakit: return "Vakit"
        case .sure:  return "Sure"
        case .kendi: return "Kendim"
        }
    }

    var simge: String {
        switch self {
        case .temel: return "circle.hexagongrid"
        case .esma:  return "sparkles"
        case .vakit: return "sun.horizon"
        case .sure:  return "book"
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
    /// Metnin tamamının Türkçe okunuşu. `okunus` listelerde görünen kısa addır
    /// ("Âyetü'l-Kürsî"); bu ise baştan sona okunuştur. Boşsa gösterilmez.
    var okunusTam: String = ""
    /// Metnin tam meali. `anlam` kısa açıklamadır; bu meâlin kendisidir.
    var meal: String = ""
    /// Zen ekranında isteğe bağlı gösterilen kısa öneri: bu zikri çekerken
    /// zihinde neye odaklanılabileceğine dair bir öneri, klasik bir usul iddiası
    /// değil. Boşsa Zen ekranında düğme çıkmaz.
    var icsellestirme: String = ""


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
        kullaniciZikri: Bool = false,
        okunusTam: String = "",
        meal: String = "",
        icsellestirme: String = ""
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
        self.okunusTam = okunusTam
        self.meal = meal
        self.icsellestirme = icsellestirme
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

// MARK: - Eski kayıtlarla uyum

extension Zikir {

    /// Hoşgörülü çözümleme — bkz. `Ayarlar.init(from:)`, aynı gerekçe.
    ///
    /// `Zikir` kullanıcının kendi zikirleriyle birlikte diske yazılıyor. Swift'in
    /// ürettiği çözümleyici, JSON'da bulunmayan bir alan için varsayılanı
    /// kullanmaz; hata fırlatır. Modele yeni bir alan eklendiği anda (`okunusTam`,
    /// `meal` gibi) eski kayıttaki zikirler çözümlenemez, `[Zikir]` çözümlemesi
    /// patlar, onunla birlikte bütün kayıt okunamaz hâle gelir ve kullanıcının
    /// sayaçları, istatistikleri, kendi zikirleri varsayılanlara döner.
    ///
    /// **Zikir'e yeni bir alan eklerken buraya da bir satır ekle.**
    init(from decoder: Decoder) throws {
        let kap = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try kap.decode(String.self, forKey: .id),
            arapca: try kap.decodeIfPresent(String.self, forKey: .arapca) ?? "",
            okunus: try kap.decodeIfPresent(String.self, forKey: .okunus) ?? "",
            anlam: try kap.decodeIfPresent(String.self, forKey: .anlam) ?? "",
            hedef: try kap.decodeIfPresent(Int.self, forKey: .hedef) ?? 0,
            kategori: try kap.decodeIfPresent(ZikirKategori.self, forKey: .kategori) ?? .kendi,
            kaynak: try kap.decodeIfPresent(String.self, forKey: .kaynak) ?? "",
            etiket: try kap.decodeIfPresent(String.self, forKey: .etiket) ?? "",
            esmaSirasi: try kap.decodeIfPresent(Int.self, forKey: .esmaSirasi),
            kullaniciZikri: try kap.decodeIfPresent(Bool.self, forKey: .kullaniciZikri) ?? false,
            okunusTam: try kap.decodeIfPresent(String.self, forKey: .okunusTam) ?? "",
            meal: try kap.decodeIfPresent(String.self, forKey: .meal) ?? "",
            icsellestirme: try kap.decodeIfPresent(String.self, forKey: .icsellestirme) ?? ""
        )
    }

    /// Ekranda gösterilecek okunuş: tam okunuş varsa o, yoksa kısa ad.
    var gosterilecekOkunus: String { okunusTam.isEmpty ? okunus : okunusTam }

    /// Ekranda gösterilecek anlam: meal varsa o, yoksa kısa anlam.
    var gosterilecekAnlam: String { meal.isEmpty ? anlam : meal }
}
