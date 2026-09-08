import AVFoundation

/// Zikir çekerken duyulan "tespih tanesi" tıklaması.
///
/// Hiçbir ses dosyası kullanmaz: her tık, dört parametreden (perde, tokluk,
/// ses seviyesi, uzunluk) anlık olarak sentezlenir. Böylece tek bir motorla
/// sınırsız çeşitte "tık" elde edilir — ince bir cam tıkırtısından ağır bir
/// metal çınlamasına kadar. Hazır sesler (bkz. `SesOnAyari`) bu dört
/// parametrenin yalnızca farklı kombinasyonlarıdır.
///
/// Sentez iki katmanın toplamıdır:
/// 1. **Vuruş (transient):** çok kısa, bant geçiren bir filtreden geçirilmiş
///    beyaz gürültü darbesi — "tık" hissini veren asıl budur.
/// 2. **Gövde (body):** perdeye göre orantılı, uyumsuz (çan/metal benzeri)
///    kısmi tonların üst üste binmesi — tokluk arttıkça bu katman
///    belirginleşir ve ses "çınlamaya" başlar.
///
/// Tasarım Haptik.swift ile aynı ilkeyi izler: üretilen tampon (buffer) bir
/// kez hesaplanıp tutulur, her vuruşta yeniden hesaplanmaz. Üst üste hızlı
/// vuruşlarda sesin kesilmemesi için birden fazla çalıcı (player) arasında
/// sırayla geçilir.
@MainActor
final class TespihSesi: ObservableObject {

    static let paylasilan = TespihSesi()

    private let ornekOrani: Double = 44100
    private let motor = AVAudioEngine()
    private let format: AVAudioFormat
    private var havuz: [AVAudioPlayerNode] = []
    private var havuzIndeksi = 0
    private var motorHazir = false

    private var mevcutParametreler: SesParametreleri?
    private var mevcutTampon: AVAudioPCMBuffer?

    private init() {
        format = AVAudioFormat(standardFormatWithSampleRate: ornekOrani, channels: 1)!
        for _ in 0..<6 {
            let dugum = AVAudioPlayerNode()
            motor.attach(dugum)
            motor.connect(dugum, to: motor.mainMixerNode, format: format)
            havuz.append(dugum)
        }
    }

    // MARK: - Yaşam döngüsü

    /// Motoru başlatır. Sayaç/vird ekranı açılırken çağrılır. Zaten
    /// çalışıyorsa bir şey yapmaz.
    func hazirla() {
        guard !motorHazir else { return }
        do {
            // .ambient: sessiz moddayken sesi kısar (klavye tıklaması gibi
            // davranır), diğer uygulamaların sesiyle çakışmaz.
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try motor.start()
            motorHazir = true
        } catch {
            motorHazir = false
        }
    }

    // MARK: - Parametre güncelleme

    /// Parametreler değiştiğinde (ayarlar ekranından ya da hazır bir ses
    /// seçildiğinde) tamponu yeniden üretir. Aynı parametrelerle tekrar
    /// çağrılırsa hiçbir şey yapmaz — sık çağırmak güvenlidir.
    func guncelle(_ p: SesParametreleri) {
        guard p != mevcutParametreler else { return }
        mevcutParametreler = p
        mevcutTampon = Self.uret(p, ornekOrani: ornekOrani, format: format)
    }

    // MARK: - Çalma

    /// Her zikir vuruşunda çağrılır.
    func cal() {
        guard motorHazir, let tampon = mevcutTampon else { return }
        let dugum = havuz[havuzIndeksi]
        havuzIndeksi = (havuzIndeksi + 1) % havuz.count
        dugum.stop()
        dugum.scheduleBuffer(tampon, at: nil, options: .interrupts)
        dugum.play()
    }

    /// Ayarlar ekranındaki pad/kaydırıcılardan ya da hazır ses seçiminden
    /// gelen anlık önizleme: motoru hazırlar, tamponu günceller ve çalar.
    func onizle(_ p: SesParametreleri) {
        hazirla()
        guncelle(p)
        cal()
    }

    // MARK: - Sentez

    private static func uret(_ p: SesParametreleri, ornekOrani: Double, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        // Perde: 150 Hz (pes) … 2500 Hz (tiz), logaritmik.
        let perdeHz = 150 * pow(2500.0 / 150.0, p.perde)
        let tokluk = max(0, min(1, p.tokluk))
        let uzunlukSaniye = 0.015 + p.uzunluk * p.uzunluk * 0.5
        let toplamSure = min(1.0, uzunlukSaniye * 3.2 + 0.03)
        let ornekSayisi = max(64, Int(toplamSure * ornekOrani))

        guard let tampon = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(ornekSayisi)) else {
            return nil
        }
        tampon.frameLength = AVAudioFrameCount(ornekSayisi)
        guard let veri = tampon.floatChannelData?[0] else { return nil }

        // Gövde: kısmi ton oranları "ton" parametresine göre iki uç arasında
        // karışır — 0'da uyumlu (sıcak, ahşap/taş gibi yuvarlak), 1'de
        // uyumsuz (çan/metal benzeri, parlak). Genlikler 1'den uzaklaştıkça
        // azalır, karakterden bağımsızdır.
        let ton = max(0, min(1, p.ton))
        let uyumluOranlar:  [Double] = [1.0, 2.00, 3.00, 4.00, 5.00]
        let uyumsuzOranlar: [Double] = [1.0, 2.41, 3.86, 5.43, 6.79]
        let oranlar: [Double] = zip(uyumluOranlar, uyumsuzOranlar).map { uyumlu, uyumsuz in
            uyumlu + (uyumsuz - uyumlu) * ton
        }
        let genlikler: [Double] = [1.0, 0.55, 0.33, 0.18, 0.10]
        // tokluk=0'da bile hafif bir perde hissi kalsın diye taban seviye.
        let govdeKarisimi = 0.15 + 0.85 * tokluk

        // Vuruş (transient): bant geçiren filtreden geçirilmiş gürültü darbesi.
        // Tokluk düştükçe darbe daha baskın ve biraz daha uzun olur — kuru,
        // "tık" ağırlıklı bir karaktere kayar. Ton, darbenin kendisini de
        // renklendirir: düşükte geniş bantlı ve donuk (odun/taş vuruşu),
        // yüksekte dar bantlı ve keskin (metal/cam pınk'ı) bir karaktere kayar.
        let vurusTau = 0.0035 + (1 - tokluk) * 0.004
        let vurusGenligi = 0.55 + (1 - tokluk) * 0.45
        let filtreMerkezi = min(perdeHz * (1.3 + ton * 0.6), ornekOrani * 0.45)
        let filtreQ = 0.65 + ton * 1.35
        let katsayilar = bandGecirenKatsayilar(merkez: filtreMerkezi, q: filtreQ, ornekOrani: ornekOrani)
        var x1 = 0.0, x2 = 0.0, y1 = 0.0, y2 = 0.0

        var ham = [Double](repeating: 0, count: ornekSayisi)
        var enBuyuk = 0.000001

        for n in 0..<ornekSayisi {
            let t = Double(n) / ornekOrani

            // Gürültüyü bant geçiren filtreden geçir (RBJ biquad, doğrudan biçim I).
            let x0 = Double.random(in: -1...1)
            let y0 = katsayilar.b0 * x0 + katsayilar.b1 * x1 + katsayilar.b2 * x2
                   - katsayilar.a1 * y1 - katsayilar.a2 * y2
            x2 = x1; x1 = x0; y2 = y1; y1 = y0

            let vurus = y0 * exp(-t / vurusTau) * vurusGenligi

            var govde = 0.0
            for i in 0..<oranlar.count {
                let f = perdeHz * oranlar[i]
                guard f < ornekOrani * 0.45 else { continue }   // Nyquist üstünde üretme
                let tau = uzunlukSaniye / (1.0 + Double(i) * 0.35)
                govde += genlikler[i] * sin(2 * Double.pi * f * t) * exp(-t / tau)
            }
            govde *= govdeKarisimi

            let ornek = vurus + govde
            ham[n] = ornek
            enBuyuk = max(enBuyuk, abs(ornek))
        }

        // Tepe normalizasyonu + ses seviyesi + yumuşak sınırlama (kulakta
        // hiçbir parametre kombinasyonu diğerinden orantısız yüksek/alçak
        // çalmasın diye).
        let kazanc = (0.06 + 0.94 * max(0, min(1, p.sesSeviyesi))) / enBuyuk
        for n in 0..<ornekSayisi {
            veri[n] = Float(tanh(ham[n] * kazanc * 1.15))
        }

        return tampon
    }

    /// RBJ bant geçiren filtre katsayıları (sabit tepe kazancı).
    private static func bandGecirenKatsayilar(
        merkez: Double, q: Double, ornekOrani: Double
    ) -> (b0: Double, b1: Double, b2: Double, a1: Double, a2: Double) {
        let w0 = 2 * Double.pi * merkez / ornekOrani
        let alpha = sin(w0) / (2 * q)
        let a0 = 1 + alpha
        return (
            b0: alpha / a0,
            b1: 0,
            b2: -alpha / a0,
            a1: (-2 * cos(w0)) / a0,
            a2: (1 - alpha) / a0
        )
    }
}

// MARK: - Parametreler

/// Tespih sesini tanımlayan dört değer. Hepsi 0…1 aralığında normalize
/// tutulur; gerçek Hz/saniye karşılıklarına sentez sırasında çevrilir —
/// böylece ayarlar ekranındaki pad ve kaydırıcılar birim bilmeden çalışır.
struct SesParametreleri: Equatable {
    /// 0 pes … 1 tiz.
    var perde: Double
    /// 0 kuru/tık … 1 dolgun/çınlayan.
    var tokluk: Double
    /// 0 sıcak/ahşap (uyumlu kısmi tonlar) … 1 parlak/metalik (uyumsuz,
    /// çan benzeri kısmi tonlar). "Tokluk" gövdenin miktarını, bu ise
    /// gövdenin rengini/karakterini belirler.
    var ton: Double
    /// 0 çok kısa … 1 uzun çınlama.
    var uzunluk: Double
    /// 0 sessiz … 1 tam seviye.
    var sesSeviyesi: Double

    init(perde: Double, tokluk: Double, ton: Double, uzunluk: Double, sesSeviyesi: Double) {
        self.perde = perde
        self.tokluk = tokluk
        self.ton = ton
        self.uzunluk = uzunluk
        self.sesSeviyesi = sesSeviyesi
    }

    init(ayarlar: Ayarlar) {
        self.init(
            perde: ayarlar.sesPerde,
            tokluk: ayarlar.sesTokluk,
            ton: ayarlar.sesTon,
            uzunluk: ayarlar.sesUzunluk,
            sesSeviyesi: ayarlar.sesSeviyesi
        )
    }
}

// MARK: - Hazır sesler

/// Pad ve kaydırıcıları tek dokunuşla belli bir noktaya taşıyan hazır
/// kombinasyonlar. Ses seviyesini değiştirmezler — o, kullanıcının kendi
/// ayarladığı genel seviyede kalır.
struct SesOnAyari: Identifiable {
    let id = UUID()
    let isim: String
    let simge: String
    let perde: Double
    let tokluk: Double
    let ton: Double
    let uzunluk: Double

    static let hepsi: [SesOnAyari] = [
        SesOnAyari(isim: "Zippo çakmağı",   simge: "flame.fill",      perde: 0.70, tokluk: 0.50, ton: 0.75, uzunluk: 0.16),
        SesOnAyari(isim: "İki taş",         simge: "mountain.2.fill", perde: 0.25, tokluk: 0.12, ton: 0.20, uzunluk: 0.08),
        SesOnAyari(isim: "Ahşap tespih",    simge: "leaf.fill",       perde: 0.40, tokluk: 0.28, ton: 0.12, uzunluk: 0.12),
        SesOnAyari(isim: "Cam bilye",       simge: "drop.fill",       perde: 0.82, tokluk: 0.65, ton: 0.88, uzunluk: 0.30),
        SesOnAyari(isim: "Deri / yumuşak",  simge: "circle.dotted",   perde: 0.30, tokluk: 0.05, ton: 0.05, uzunluk: 0.05),
        SesOnAyari(isim: "Metal halka",     simge: "bell.fill",       perde: 0.78, tokluk: 0.92, ton: 1.00, uzunluk: 0.55),
    ]
}
