import Foundation

// MARK: - Hatırlatma türü

/// Hatırlatmanın neyi hatırlattığı. Metni tür belirler; kullanıcı dilerse
/// kendi metnini yazabilir.
enum HatirlatmaTuru: String, Codable, CaseIterable, Identifiable {
    /// Vird programı: "Virdin seni bekliyor."
    case vird
    /// Hedefler sekmesi: "Hedeflerine bakmanın vakti."
    case hedef
    /// Belirli bir zikir.
    case zikir
    /// Serbest: yalnızca kullanıcının kendi yazdığı metin.
    case serbest

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .vird:    return "Vird"
        case .hedef:   return "Hedefler"
        case .zikir:   return "Zikir"
        case .serbest: return "Serbest"
        }
    }

    var simge: String {
        switch self {
        case .vird:    return "list.number"
        case .hedef:   return "target"
        case .zikir:   return "circle.circle"
        case .serbest: return "bell"
        }
    }

    /// Bildirimin başlığı.
    var varsayilanBaslik: String {
        switch self {
        case .vird:    return "Vird"
        case .hedef:   return "Hedeflerin"
        case .zikir:   return "Zikir"
        case .serbest: return "Hatırlatma"
        }
    }

    /// Bildirimin gövdesi.
    ///
    /// Metin **zamanlanırken** yazılır, bildirim çalarken değil: iOS ileri
    /// tarihli bir bildirimin metnini çalma ânında hesaplatmaz. Bu yüzden
    /// "hedefine 40 kaldı" gibi o âna ait bir sayı yazılamaz — yazılsaydı
    /// çaldığında çoktan yanlış olurdu. Metinler bilerek sayısızdır.
    var varsayilanMetin: String {
        switch self {
        case .vird:    return "Virdin seni bekliyor."
        case .hedef:   return "Hedeflerine bakmanın vakti."
        case .zikir:   return "Zikir vakti."
        case .serbest: return "Hatırlatma."
        }
    }
}

// MARK: - Hatırlatıcı

/// Kullanıcının kendi kurduğu tek bir hatırlatma.
struct Hatirlatici: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var acik: Bool = true
    /// 0–23.
    var saat: Int = 6
    /// 0–59.
    var dakika: Int = 30
    /// `Calendar.component(.weekday)` ile aynı: 1 = Pazar … 7 = Cumartesi.
    /// Boş küme "her gün" demektir.
    var gunler: Set<Int> = []
    var tur: HatirlatmaTuru = .vird
    /// `tur == .zikir` ise hangi zikir.
    var zikirID: String? = nil
    /// Kullanıcının kendi metni; boşsa türün varsayılanı kullanılır.
    var metin: String = ""

    var herGun: Bool { gunler.isEmpty || gunler.count == 7 }

    /// "06:30"
    var saatMetni: String {
        String(format: "%02d:%02d", saat, dakika)
    }

    /// "Her gün" · "Pazartesi, Perşembe"
    var gunMetni: String {
        if herGun { return "Her gün" }
        return gunler.sorted()
            .compactMap { GunVirdi.gunAdlari[$0] }
            .joined(separator: ", ")
    }

    /// Bildirimde görünecek gövde.
    func govde(zikirAdi: String?) -> String {
        let temiz = metin.trimmingCharacters(in: .whitespacesAndNewlines)
        if !temiz.isEmpty { return temiz }
        if tur == .zikir, let zikirAdi { return "\(zikirAdi) — zikir vakti." }
        return tur.varsayilanMetin
    }

    /// Bildirim kimliklerinin ön eki. Yeniden kurarken bu önekle silinir.
    var kimlikOneki: String { "hatirlatici-\(id.uuidString)" }
}
