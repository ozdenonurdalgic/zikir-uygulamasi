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
        case .surukleme: return "Parmağını yukarı at ileri, aşağı at geri sayar. Her hamle bir sayar."
        }
    }

    var simge: String {
        switch self {
        case .dokunma:   return "hand.tap"
        case .surukleme: return "hand.draw"
        }
    }
}

// MARK: - Titreşim şiddeti

/// Vuruş profili.
///
/// CoreHaptics'te **yoğunluk** vuruşun gücünü, **keskinlik** ise karakterini belirler:
/// yüksek keskinlik ince ve cırlak bir "tık", düşük keskinlik derin ve tok bir "güm"
/// hissi verir. Ağır hissettirmek için yoğunluk artarken keskinlik *düşürülür* —
/// ikisini birlikte yükseltmek vuruşu ağırlaştırmaz, inceltir.
enum TitresimSiddeti: String, Codable, CaseIterable, Identifiable {
    case kapali
    case cokHafif
    case hafif
    case orta
    case guclu
    case agir

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali:   return "Kapalı"
        case .cokHafif: return "Çok hafif"
        case .hafif:    return "Hafif"
        case .orta:     return "Orta"
        case .guclu:    return "Güçlü"
        case .agir:     return "Ağır"
        }
    }

    var aciklama: String {
        switch self {
        case .kapali:   return "Vuruşlarda titreşim yok."
        case .cokHafif: return "Küçük, keskin bir tık."
        case .hafif:    return "Hafif ama net."
        case .orta:     return "Dolgun, dengeli vuruş."
        case .guclu:    return "Kalın ve tok."
        case .agir:     return "Derin, ağırlığı hissedilen vuruş — tespih tanesi gibi."
        }
    }

    /// Vuruş gücü (0…1).
    var yogunluk: Float {
        switch self {
        case .kapali:   return 0
        case .cokHafif: return 0.30
        case .hafif:    return 0.52
        case .orta:     return 0.74
        case .guclu:    return 0.92
        case .agir:     return 1.0
        }
    }

    /// Vuruş karakteri (0…1). Düşük = derin/tok, yüksek = ince/keskin.
    var keskinlik: Float {
        switch self {
        case .kapali:   return 0
        case .cokHafif: return 0.85
        case .hafif:    return 0.68
        case .orta:     return 0.46
        case .guclu:    return 0.26
        case .agir:     return 0.06
        }
    }

    /// Vuruşun ardına kısa bir "gövde" (sürekli titreşim) eklensin mi?
    /// Ağırlık hissini asıl veren budur.
    var govdeSuresi: TimeInterval {
        switch self {
        case .guclu: return 0.055
        case .agir:  return 0.09
        default:     return 0
        }
    }

    /// CoreHaptics yoksa kullanılacak UIKit karşılığı.
    var yedekStil: Int {
        switch self {
        case .kapali:   return -1
        case .cokHafif: return 0   // soft
        case .hafif:    return 1   // light
        case .orta:     return 2   // medium
        case .guclu:    return 3   // heavy
        case .agir:     return 4   // heavy + rigid çifti
        }
    }
}

// MARK: - Doruk deseni

/// Doruk noktalarında (33'te bir, hedefte vb.) çalınacak titreşim deseni.
enum DorukDeseni: String, Codable, CaseIterable, Identifiable {
    case kapali
    case ciftVurus
    case yukselen
    case dalga
    case cekic
    case sistem

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali:    return "Kapalı"
        case .ciftVurus: return "Çift vuruş"
        case .yukselen:  return "Yükselen"
        case .dalga:     return "Dalga"
        case .cekic:     return "Çekiç"
        case .sistem:    return "Sistem bildirimi"
        }
    }

    var aciklama: String {
        switch self {
        case .kapali:    return "Doruklarda ayrı bir titreşim olmaz."
        case .ciftVurus: return "İki kısa, net vuruş."
        case .yukselen:  return "Gücü artan üç vuruş."
        case .dalga:     return "Yumuşak, uzayan bir dalga."
        case .cekic:     return "Tek, derin ve ağır bir darbe."
        case .sistem:    return "iOS'un standart başarı titreşimi."
        }
    }
}

// MARK: - Ayarlar

struct Ayarlar: Codable, Equatable {

    // Görünüm
    var tema: Tema = .sistem

    // Sayma
    var saymaModu: SaymaModu = .dokunma
    /// Sürükleme modunda yukarı/aşağı yönlerini ters çevirir.
    var suruklemeTersCevir: Bool = false
    /// Sürüklemenin sayması için gereken en az dikey mesafe (punto).
    var suruklemeEsigi: Double = 26
    /// Açıkken parmak kalkmadan da her eşikte bir sayar (tespih çevirir gibi).
    /// Kapalıyken her dokunuş+kaydırma yalnızca bir sayar — varsayılan davranış.
    var suruklemeCoklu: Bool = false

    // Ses (tespih tıklaması)
    /// Her vuruşta sentezlenmiş bir "tık" sesi çalınsın mı. Titreşimden bağımsızdır,
    /// ikisi aynı anda açık olabilir.
    var sesAcik: Bool = false
    /// Genel ses seviyesi (0…1).
    var sesSeviyesi: Double = 0.75
    /// Perde: 0 pes, 1 tiz.
    var sesPerde: Double = 0.55
    /// Tokluk: 0 kuru/tık, 1 dolgun/çınlayan.
    var sesTokluk: Double = 0.40
    /// Ton (renk): 0 sıcak/ahşap (uyumlu kısmi tonlar), 1 parlak/metalik
    /// (uyumsuz, çan benzeri kısmi tonlar). Tokluk "ne kadar gövde var"ı,
    /// bu ise "o gövdenin karakteri ne"yi belirler.
    var sesTon: Double = 0.5
    /// Uzunluk: 0 çok kısa, 1 uzun çınlama.
    var sesUzunluk: Double = 0.18

    // Titreşim
    var vurusTitresimi: TitresimSiddeti = .orta
    var dorukDeseni: DorukDeseni = .ciftVurus
    /// Kaç zikirde bir doruk sayılsın (0 = kapalı).
    var dorukAraligi: Int = 33
    var hedefteTitresim: Bool = true
    var geriSayimTitresimi: Bool = true

    // Sayaç ekranı
    var kalaniGoster: Bool = false
    var ekranAcikKalsin: Bool = true
    var hedefteOtomatikSifirla: Bool = false
    var arapcaGoster: Bool = true
    var anlamGoster: Bool = true
    var ebcedGoster: Bool = true

    static let varsayilan = Ayarlar()
}
