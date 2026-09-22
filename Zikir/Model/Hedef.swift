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
/// **Zikrin kendi `hedef` alanından farklıdır.** Oradaki hedef bir *oturumun*
/// hedefidir (33 çek, sonra sayaç başa döner). Buradaki ise *dönem* hedefidir:
/// "günde 100", "haftada 500".
///
/// Sayım ayrıca tutulmaz: ilerleme, zaten kaydedilen günlük toplamlardan
/// hesaplanır (bkz. `ZikirDepo.donemToplami`). Böylece zikri nereden çekersen
/// çek (sayaç, vird, zen, otomatik) hedefe işler.
struct Hedef: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var zikirID: String
    var adet: Int
    var duzen: HedefDuzeni = .gun
}

// MARK: - Klasör (eski biçim)

/// **Eski biçim.** Hedefler bir zamanlar klasörlere bölünüyordu; klasör
/// katmanı kaldırıldı ve hedefler tek düz listeye taşındı. Bu tip yalnızca
/// eski kayıtları okuyup düzleştirmek için duruyor — yeni kayıtlarda boş
/// yazılır (bkz. `ZikirDepo.uygula`).
struct HedefKlasoru: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var ad: String
    var simge: String = "folder"
    var hedefler: [Hedef] = []
}
