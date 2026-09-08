import Foundation

// MARK: - Düzen

/// Hedefin ölçüldüğü dönem. Günden başlar, yukarı doğru gider.
enum HedefDuzeni: String, Codable, CaseIterable, Identifiable {
    case gun
    case hafta
    case ay
    case yil

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .gun:   return "Günlük"
        case .hafta: return "Haftalık"
        case .ay:    return "Aylık"
        case .yil:   return "Yıllık"
        }
    }

    /// "günde", "haftada" — cümle içinde kullanmak için.
    var icinde: String {
        switch self {
        case .gun:   return "günde"
        case .hafta: return "haftada"
        case .ay:    return "ayda"
        case .yil:   return "yılda"
        }
    }

    /// Dönemin sınırları bu takvim birimine göre bulunur.
    var takvimBirimi: Calendar.Component {
        switch self {
        case .gun:   return .day
        case .hafta: return .weekOfYear
        case .ay:    return .month
        case .yil:   return .year
        }
    }
}

// MARK: - Hedef

/// "Şu zikirden şu dönemde şu kadar" — tek bir hedef satırı.
///
/// Sayım ayrıca tutulmaz: ilerleme, zaten kaydedilen günlük toplamlardan
/// hesaplanır. Böylece zikri nereden çekersen çek (sayaç, vird, zen, otomatik)
/// hedefe işler.
struct Hedef: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var zikirID: String
    var adet: Int
    var duzen: HedefDuzeni = .gun
}

// MARK: - Klasör

/// Hedefleri bir arada tutan klasör: "Sabah", "Şifa niyetine", "Ramazan" gibi.
struct HedefKlasoru: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var ad: String
    var simge: String = "folder"
    var hedefler: [Hedef] = []
}
