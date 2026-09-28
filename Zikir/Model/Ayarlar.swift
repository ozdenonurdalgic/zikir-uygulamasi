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
    case sarsici

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali:   return "Kapalı"
        case .cokHafif: return "Çok hafif"
        case .hafif:    return "Hafif"
        case .orta:     return "Orta"
        case .guclu:    return "Güçlü"
        case .agir:     return "Ağır"
        case .sarsici:  return "Sarsıcı"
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
        case .sarsici:  return "En üst kademe: üst üste binen darbeler ve uzun gövde. Elde belirgin biçimde hissedilir."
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
        case .sarsici:  return 1.0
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
        case .sarsici:  return 0.0
        }
    }

    /// Vuruşun ardına kısa bir "gövde" (sürekli titreşim) eklensin mi?
    /// Ağırlık hissini asıl veren budur.
    var govdeSuresi: TimeInterval {
        switch self {
        case .orta:    return 0.030
        case .guclu:   return 0.085
        case .agir:    return 0.150
        case .sarsici: return 0.240
        default:       return 0
        }
    }

    /// Ana darbenin ardına eklenen **pekiştirme darbesi** sayısı.
    ///
    /// Tek bir darbede yoğunluğun tavanı 1.0'dır; "daha güçlü" bir vuruş
    /// istendiğinde artırılacak başka bir sayı yoktur. Gücü asıl veren,
    /// Taptic motorunu birkaç on milisaniye arayla arka arkaya sürmektir:
    /// kulak bunu tek bir vuruş olarak duyar ama el, ağırlığı belirgin
    /// biçimde daha fazla hisseder.
    var pekistirme: Int {
        switch self {
        case .kapali, .cokHafif, .hafif: return 0
        case .orta:    return 1
        case .guclu:   return 3
        case .agir:    return 5
        case .sarsici: return 7
        }
    }

    /// Sürekli gövde tek katman yerine **üst üste iki katman** mı sürülsün?
    ///
    /// CoreHaptics çakışan olayları toplar; aynı anda iki sürekli olay
    /// çalmak motoru tek olayın ulaşabildiğinden biraz daha sert sürer.
    var ciftGovde: Bool {
        switch self {
        case .guclu, .agir, .sarsici: return true
        default: return false
        }
    }

    /// CoreHaptics deseniyle **aynı anda** iOS'un kendi darbe geri bildirimi de
    /// tetiklensin mi? İki ayrı yoldan sürülen motor daha tok vurur.
    var sistemDarbesiEkle: Bool {
        switch self {
        case .agir, .sarsici: return true
        default: return false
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
        case .sarsici:  return 5   // arka arkaya heavy darbeler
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
    /// Her vuruşta ses çalınsın mı. Titreşimden bağımsızdır, ikisi aynı anda
    /// açık olabilir.
    var sesAcik: Bool = false
    /// Hangi ses. Hazır kayıtlardan biri ya da `.motor` (kendi sentezi).
    var vurusSesi: VurusSesi = .tespih
    /// Zen ekranının fon sesi.
    var zenArkaSes: ArkaSes = .kapali
    /// Fon sesinin seviyesi (0…1).
    var zenArkaSeviye: Double = 0.35
    /// Zen ve metronom zeminindeki ışık dalgalarının şiddeti (0 kapalı … 2).
    var zenDalgaSiddeti: Double = 1.0
    /// Işık dalgalarının akış hızı (0,25 çok yavaş … 2,5).
    var zenDalgaHizi: Double = 1.0
    /// Taş çarkın ağırlığı (0 hafif … 1 ağır).
    var carkAgirligi: Double = 0.6
    /// Taş çark dişten dişe geçerken çalan ses. Genel ses anahtarından
    /// bağımsız; kapatmak için `.kapali`.
    var carkSesi: VurusSesi = .kayitTasKayma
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
    /// Doku: 0 tek nota (tek sinüs), 1 geniş, kümelenmiş kipler. Gerçek bir
    /// tane tek nota çalmaz; birbirine yakın birkaç kipin vuruşması sesi
    /// dolgunlaştırır ve stereo alan açar.
    var sesDoku: Double = 0.6
    /// Uzunluk: 0 çok kısa, 1 uzun çınlama.
    var sesUzunluk: Double = 0.18

    // Titreşim
    var vurusTitresimi: TitresimSiddeti = .orta
    var dorukDeseni: DorukDeseni = .ciftVurus
    /// Kaç zikirde bir doruk sayılsın (0 = kapalı).
    var dorukAraligi: Int = 33
    var hedefteTitresim: Bool = true
    var geriSayimTitresimi: Bool = true
    /// Zen modunda dalgalar yayılırken hafif, sönümlenen bir titreşim çalsın mı.
    var zenDalgaTitresimi: Bool = true

    // Otomatik zikir (metronom)
    /// Başlangıç temposu — vuruş/dakika.
    var otomatikTempo: Double = 60
    /// Tempo zamanla artsın mı (tekkede zikrin yavaştan açılması gibi).
    var otomatikHizlanma: Bool = false
    /// Hızlanmanın ulaşacağı tempo.
    var otomatikVarisTempo: Double = 110
    /// Varış temposuna kaç dakikada çıkılacağı.
    var otomatikHizlanmaDakika: Double = 5
    /// Otomatik modda ses çalsın mı. Elle çekerken kullanılan `sesAcik`tan
    /// ayrıdır: camide yalnız titreşim, araçta yalnız ses istenebilir.
    var otomatikSes: Bool = true
    /// Otomatik modda titreşim olsun mu.
    var otomatikTitresim: Bool = true

    // Sayaç ekranı
    var kalaniGoster: Bool = false
    /// Sayının altında devir satırı ("devir 100 · 12. devir") görünsün mü.
    var devirGoster: Bool = true
    var ekranAcikKalsin: Bool = true
    var hedefteOtomatikSifirla: Bool = false
    var arapcaGoster: Bool = true
    var anlamGoster: Bool = true
    var ebcedGoster: Bool = true

    static let varsayilan = Ayarlar()
}

// MARK: - Eski kayıtlarla uyum

extension Ayarlar {

    /// Hoşgörülü çözümleme.
    ///
    /// Swift'in kendi ürettiği çözümleyici, JSON'da **bulunmayan** bir alan
    /// için varsayılan değeri kullanmaz; hata fırlatır. Yani uygulamaya yeni
    /// bir ayar eklendiği anda, daha önce kaydedilmiş dosya okunamaz hâle
    /// gelir. `ZikirDepo` çözümleme başarısız olunca her şeyi varsayılanlarla
    /// başlattığı için, tek bir yeni ayar kullanıcının bütün verisini
    /// (sayaçlar, istatistikler, kendi zikirleri, vird ilerlemesi) silebilir.
    ///
    /// Bu yüzden her alan `decodeIfPresent` ile okunur: eksik olan alan
    /// sessizce varsayılanına düşer, kaydın gerisi ayakta kalır.
    ///
    /// **Yeni bir ayar eklerken buraya da bir satır eklemeyi unutma.**
    init(from decoder: Decoder) throws {
        let kap = try decoder.container(keyedBy: CodingKeys.self)
        let v = Ayarlar()
        self.init()

        // Görünüm
        tema = try kap.decodeIfPresent(Tema.self, forKey: .tema) ?? v.tema

        // Sayma
        saymaModu = try kap.decodeIfPresent(SaymaModu.self, forKey: .saymaModu) ?? v.saymaModu
        suruklemeTersCevir = try kap.decodeIfPresent(Bool.self, forKey: .suruklemeTersCevir) ?? v.suruklemeTersCevir
        suruklemeEsigi = try kap.decodeIfPresent(Double.self, forKey: .suruklemeEsigi) ?? v.suruklemeEsigi
        suruklemeCoklu = try kap.decodeIfPresent(Bool.self, forKey: .suruklemeCoklu) ?? v.suruklemeCoklu

        // Ses
        sesAcik = try kap.decodeIfPresent(Bool.self, forKey: .sesAcik) ?? v.sesAcik
        vurusSesi = try kap.decodeIfPresent(VurusSesi.self, forKey: .vurusSesi) ?? v.vurusSesi
        zenArkaSes = try kap.decodeIfPresent(ArkaSes.self, forKey: .zenArkaSes) ?? v.zenArkaSes
        zenArkaSeviye = try kap.decodeIfPresent(Double.self, forKey: .zenArkaSeviye) ?? v.zenArkaSeviye
        zenDalgaSiddeti = try kap.decodeIfPresent(Double.self, forKey: .zenDalgaSiddeti) ?? v.zenDalgaSiddeti
        zenDalgaHizi = try kap.decodeIfPresent(Double.self, forKey: .zenDalgaHizi) ?? v.zenDalgaHizi
        carkAgirligi = try kap.decodeIfPresent(Double.self, forKey: .carkAgirligi) ?? v.carkAgirligi
        carkSesi = try kap.decodeIfPresent(VurusSesi.self, forKey: .carkSesi) ?? v.carkSesi
        sesSeviyesi = try kap.decodeIfPresent(Double.self, forKey: .sesSeviyesi) ?? v.sesSeviyesi
        sesPerde = try kap.decodeIfPresent(Double.self, forKey: .sesPerde) ?? v.sesPerde
        sesTokluk = try kap.decodeIfPresent(Double.self, forKey: .sesTokluk) ?? v.sesTokluk
        sesTon = try kap.decodeIfPresent(Double.self, forKey: .sesTon) ?? v.sesTon
        sesDoku = try kap.decodeIfPresent(Double.self, forKey: .sesDoku) ?? v.sesDoku
        sesUzunluk = try kap.decodeIfPresent(Double.self, forKey: .sesUzunluk) ?? v.sesUzunluk

        // Titreşim
        vurusTitresimi = try kap.decodeIfPresent(TitresimSiddeti.self, forKey: .vurusTitresimi) ?? v.vurusTitresimi
        dorukDeseni = try kap.decodeIfPresent(DorukDeseni.self, forKey: .dorukDeseni) ?? v.dorukDeseni
        dorukAraligi = try kap.decodeIfPresent(Int.self, forKey: .dorukAraligi) ?? v.dorukAraligi
        hedefteTitresim = try kap.decodeIfPresent(Bool.self, forKey: .hedefteTitresim) ?? v.hedefteTitresim
        geriSayimTitresimi = try kap.decodeIfPresent(Bool.self, forKey: .geriSayimTitresimi) ?? v.geriSayimTitresimi
        zenDalgaTitresimi = try kap.decodeIfPresent(Bool.self, forKey: .zenDalgaTitresimi) ?? v.zenDalgaTitresimi

        // Otomatik zikir
        otomatikTempo = try kap.decodeIfPresent(Double.self, forKey: .otomatikTempo) ?? v.otomatikTempo
        otomatikHizlanma = try kap.decodeIfPresent(Bool.self, forKey: .otomatikHizlanma) ?? v.otomatikHizlanma
        otomatikVarisTempo = try kap.decodeIfPresent(Double.self, forKey: .otomatikVarisTempo) ?? v.otomatikVarisTempo
        otomatikHizlanmaDakika = try kap.decodeIfPresent(Double.self, forKey: .otomatikHizlanmaDakika) ?? v.otomatikHizlanmaDakika
        otomatikSes = try kap.decodeIfPresent(Bool.self, forKey: .otomatikSes) ?? v.otomatikSes
        otomatikTitresim = try kap.decodeIfPresent(Bool.self, forKey: .otomatikTitresim) ?? v.otomatikTitresim

        // Sayaç ekranı
        kalaniGoster = try kap.decodeIfPresent(Bool.self, forKey: .kalaniGoster) ?? v.kalaniGoster
        devirGoster = try kap.decodeIfPresent(Bool.self, forKey: .devirGoster) ?? v.devirGoster
        ekranAcikKalsin = try kap.decodeIfPresent(Bool.self, forKey: .ekranAcikKalsin) ?? v.ekranAcikKalsin
        hedefteOtomatikSifirla = try kap.decodeIfPresent(Bool.self, forKey: .hedefteOtomatikSifirla) ?? v.hedefteOtomatikSifirla
        arapcaGoster = try kap.decodeIfPresent(Bool.self, forKey: .arapcaGoster) ?? v.arapcaGoster
        anlamGoster = try kap.decodeIfPresent(Bool.self, forKey: .anlamGoster) ?? v.anlamGoster
        ebcedGoster = try kap.decodeIfPresent(Bool.self, forKey: .ebcedGoster) ?? v.ebcedGoster
    }
}
