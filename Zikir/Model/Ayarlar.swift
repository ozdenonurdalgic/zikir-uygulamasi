import Foundation

// MARK: - Sayma modu

enum SaymaModu: String, Codable, CaseIterable, Identifiable {
    /// Ekrana dokun → +1
    case dokunma
    /// Yukarı kaydır → +1, aşağı kaydır → −1
    case surukleme

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .dokunma:   return "Dokunma"
        case .surukleme: return "Sürükleme"
        }
    }

    var aciklama: String {
        switch self {
        case .dokunma:   return "Ekranın herhangi bir yerine dokun, sayaç bir artar."
        case .surukleme: return "Parmağını yukarı at ileri, aşağı at geri sayar."
        }
    }

    var simge: String {
        switch self {
        case .dokunma:   return "hand.tap"
        case .surukleme: return "hand.draw"
        }
    }
}

// MARK: - Titreşim

enum TitresimSiddeti: String, Codable, CaseIterable, Identifiable {
    case kapali
    case cokHafif
    case hafif
    case orta
    case guclu

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali:   return "Kapalı"
        case .cokHafif: return "Çok hafif"
        case .hafif:    return "Hafif"
        case .orta:     return "Orta"
        case .guclu:    return "Güçlü"
        }
    }

    /// CoreHaptics / UIImpact yoğunluğu (0…1)
    var yogunluk: Float {
        switch self {
        case .kapali:   return 0
        case .cokHafif: return 0.25
        case .hafif:    return 0.45
        case .orta:     return 0.70
        case .guclu:    return 1.0
        }
    }

    /// Vuruşun keskinliği (0…1) — düşük değer yumuşak, yüksek değer net "tık".
    var keskinlik: Float {
        switch self {
        case .kapali:   return 0
        case .cokHafif: return 0.3
        case .hafif:    return 0.5
        case .orta:     return 0.7
        case .guclu:    return 0.9
        }
    }
}

/// Doruk noktalarında (33'te bir, hedefte vb.) çalınacak titreşim deseni.
enum DorukDeseni: String, Codable, CaseIterable, Identifiable {
    case kapali
    case ciftVurus
    case yukselen
    case dalga
    case sistem

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali:     return "Kapalı"
        case .ciftVurus:  return "Çift vuruş"
        case .yukselen:   return "Yükselen"
        case .dalga:      return "Dalga"
        case .sistem:     return "Sistem bildirimi"
        }
    }

    var aciklama: String {
        switch self {
        case .kapali:    return "Doruklarda ayrı bir titreşim olmaz."
        case .ciftVurus: return "İki kısa, net vuruş."
        case .yukselen:  return "Gücü artan üç vuruş."
        case .dalga:     return "Yumuşak, uzayan bir dalga."
        case .sistem:    return "iOS'un standart başarı titreşimi."
        }
    }
}

// MARK: - Ayarlar

struct Ayarlar: Codable, Equatable {
    var saymaModu: SaymaModu = .dokunma

    /// Sürükleme modunda yukarı/aşağı yönlerini ters çevirir.
    var suruklemeTersCevir: Bool = false
    /// Sürüklemenin sayması için gereken en az dikey mesafe (punto).
    var suruklemeEsigi: Double = 28

    /// Her vuruşta hissedilen titreşim.
    var vurusTitresimi: TitresimSiddeti = .hafif
    /// Doruk noktalarındaki desen.
    var dorukDeseni: DorukDeseni = .ciftVurus
    /// Kaç zikirde bir doruk sayılsın (0 = kapalı).
    var dorukAraligi: Int = 33
    /// Hedefe ulaşınca ayrı ve daha belirgin bir titreşim.
    var hedefteTitresim: Bool = true
    /// Geri sayımlarda (eksiye giden vuruşlarda) da titreşim olsun mu.
    var geriSayimTitresimi: Bool = true

    /// Sayaç ekranında hedefe kalanı göster (kapalıysa çekilen sayıyı gösterir).
    var kalaniGoster: Bool = false
    /// Zikir çekerken ekran kapanmasın.
    var ekranAcikKalsin: Bool = true
    /// Hedefe ulaşınca sayaç kendiliğinden sıfırlansın.
    var hedefteOtomatikSifirla: Bool = false
    /// Sayaç ekranında Arapça metni göster.
    var arapcaGoster: Bool = true
    /// Sayaç ekranında anlamı göster.
    var anlamGoster: Bool = true
    /// Ebced değerini listelerde göster.
    var ebcedGoster: Bool = true

    static let varsayilan = Ayarlar()
}
