import AVFoundation

// MARK: - Sönümlenen kip (mode)

/// Sönerek titreşen tek bir bileşen: `genlik · sin(2πft + faz) · e^(−t/τ)`.
///
/// Her örnekte `sin` çağırmak yerine karmaşık düzlemde tek bir çarpma yapılır
/// (sayısal rezonatör): nokta her adımda hem döner hem küçülür, yani sönüm de
/// bedavaya gelir. Onlarca kip aynı anda çalıştığı için bu fark önemlidir.
private struct Kip {
    private var re: Double
    private var im: Double
    private let cr: Double
    private let ci: Double

    init(genlik: Double, frekans: Double, tau: Double, faz: Double, ornekOrani: Double) {
        let sonum = exp(-1 / (tau * ornekOrani))
        let aci = 2 * Double.pi * frekans / ornekOrani
        cr = sonum * cos(aci)
        ci = sonum * sin(aci)
        re = genlik * cos(faz)
        im = genlik * sin(faz)
    }

    /// Bir örnek ilerletir ve o örnekteki değeri döner.
    mutating func ilerle() -> Double {
        let yeniRe = re * cr - im * ci
        im = re * ci + im * cr
        re = yeniRe
        return im
    }
}

// MARK: - Tespih sesi

/// Zikir çekerken duyulan "tespih tanesi" tıklaması.
///
/// Hiçbir ses dosyası kullanmaz; her tık beş parametreden (perde, tokluk, ton,
/// doku, uzunluk) ve genel ses seviyesinden anlık olarak sentezlenir.
///
/// ## Neden tek nota gibi duyulmasın diye
///
/// Gerçek bir tespih tanesi tek bir nota çalmaz. Vurulan küçük bir katı cisim
/// aynı anda pek çok **kipte** titreşir: bunlar birbirine yakın, birbiriyle tam
/// uyumsuz frekanslardır, farklı hızlarda sönerler ve aralarındaki küçük
/// farklar "vuruş" (beating) yaratır — kulağın dolgun, canlı diye duyduğu şey
/// budur. Üstüne tane, çarpıp sekerek ikinci kez küçük bir vuruş yapar. Motor
/// bunların hepsini taklit eder:
///
/// 1. **Vuruş gürültüsü** — iki ayrı bant geçiren filtreden geçirilmiş kısa
///    gürültü darbesi: biri parlak "tık", diğeri alttan gelen gövde.
/// 2. **Kip kümeleri** — her kısmi ton tek bir sinüs değil, akordu hafifçe
///    kaydırılmış bir çifttir. Kayma (doku) arttıkça ses tek notadan uzaklaşıp
///    genişler; kayma sağ ve sol kanalda ters yöne verildiği için stereo bir
///    alan da doğar.
/// 3. **Sekme** — kuru sinyalin 20–40 ms geciktirilmiş, kısılmış kopyası:
///    tanenin ikinci kez değmesi.
/// 4. **Oda** — birkaç milisaniyelik iki yansıma; sesi "kutunun içinden"
///    çıkarır.
///
/// ## Sönüm
///
/// Tampon, sesin gerçekten sönmesine yetecek kadar uzun tutulur (yedi zaman
/// sabiti) ve sonuna kısa bir kapanış rampası konur. Aksi hâlde ses hâlâ
/// duyulur bir genlikteyken tampon biter ve kulak bunu "kırpılmış" diye duyar.
@MainActor
final class TespihSesi: ObservableObject {

    static let paylasilan = TespihSesi()

    private static let ornekOrani: Double = 44100
    private static let kanalSayisi = 2

    private let motor = AVAudioEngine()
    private let format: AVAudioFormat
    private var havuz: [AVAudioPlayerNode] = []
    private var havuzIndeksi = 0
    private var motorHazir = false

    private var mevcutParametreler: SesParametreleri?
    private var mevcutTampon: AVAudioPCMBuffer?
    private var uretimGorevi: Task<Void, Never>?

    private init() {
        format = Self.sesBicimi()
        for _ in 0..<8 {
            let dugum = AVAudioPlayerNode()
            motor.attach(dugum)
            motor.connect(dugum, to: motor.mainMixerNode, format: format)
            havuz.append(dugum)
        }
    }

    private nonisolated static func sesBicimi() -> AVAudioFormat {
        AVAudioFormat(standardFormatWithSampleRate: ornekOrani,
                      channels: AVAudioChannelCount(kanalSayisi))!
    }

    // MARK: - Yaşam döngüsü

    /// Motoru başlatır. Sayaç / vird / zen ekranı açılırken çağrılır.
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

    /// Parametreler değiştiğinde tamponu yeniden üretir.
    ///
    /// Üretim arka planda yapılır: uzun ve dokulu bir sesin bütün kipleri
    /// örnek örnek hesaplanır, bu da hata ayıklama derlemesinde yüz
    /// milisaniyeyi bulabilir. Ana iş parçacığında yapılsaydı ayarlar
    /// ekranındaki kaydırıcı takılırdı.
    func guncelle(_ p: SesParametreleri, sonraCal: Bool = false) {
        guard p != mevcutParametreler else {
            if sonraCal { cal() }
            return
        }
        mevcutParametreler = p
        uretimGorevi?.cancel()
        uretimGorevi = Task.detached(priority: .userInitiated) { [weak self] in
            let ornekler = TespihSesi.ornekleriUret(p)
            await MainActor.run { [weak self] in
                guard let self, self.mevcutParametreler == p else { return }
                self.mevcutTampon = self.tamponYap(ornekler)
                if sonraCal { self.cal() }
            }
        }
    }

    /// Ayarlar ekranındaki pad, kaydırıcı ve hazır seslerden gelen önizleme.
    func onizle(_ p: SesParametreleri) {
        hazirla()
        guncelle(p, sonraCal: true)
    }

    // MARK: - Çalma

    /// Her zikir vuruşunda çağrılır. Uzun sesler üst üste binebilsin diye
    /// çalıcılar arasında sırayla geçilir.
    func cal() {
        guard motorHazir, let tampon = mevcutTampon else { return }
        let dugum = havuz[havuzIndeksi]
        havuzIndeksi = (havuzIndeksi + 1) % havuz.count
        dugum.stop()
        dugum.scheduleBuffer(tampon, at: nil, options: .interrupts)
        dugum.play()
    }

    private func tamponYap(_ ornekler: [[Float]]) -> AVAudioPCMBuffer? {
        guard let ilk = ornekler.first, !ilk.isEmpty,
              let tampon = AVAudioPCMBuffer(pcmFormat: format,
                                            frameCapacity: AVAudioFrameCount(ilk.count)),
              let kanallar = tampon.floatChannelData
        else { return nil }

        tampon.frameLength = AVAudioFrameCount(ilk.count)
        for kanal in 0..<min(Int(format.channelCount), ornekler.count) {
            ornekler[kanal].withUnsafeBufferPointer { kaynak in
                kanallar[kanal].update(from: kaynak.baseAddress!, count: ilk.count)
            }
        }
        return tampon
    }

    // MARK: - Sentez

    /// Kanal başına örnekleri üretir. Ana iş parçacığından bağımsızdır.
    private nonisolated static func ornekleriUret(_ p: SesParametreleri) -> [[Float]] {
        let sr = ornekOrani
        let perdeHz = 150 * pow(2500.0 / 150.0, kirp(p.perde))
        let tokluk = kirp(p.tokluk)
        let ton = kirp(p.ton)
        let doku = kirp(p.doku)
        let uzunluk = kirp(p.uzunluk)

        // Gövdenin sönüm zaman sabiti.
        let tau = 0.02 + uzunluk * uzunluk * 0.9            // 0,02 … 0,92 sn
        // Tanenin sekmesi (ikinci değme) — kuru ses ne kadar tok ise o kadar geç.
        let sekme = 0.018 + (1 - tokluk) * 0.020

        // Tampon sesin sönmesine yetecek kadar uzun olmalı: yedi zaman sabiti
        // sonunda genlik binde bire iner. Burada eskiden 1 saniyelik sabit bir
        // tavan vardı; uzun sesler hâlâ duyulur bir genlikteyken kesildiği için
        // kırpılmış gibi duyuluyordu.
        let toplamSure = min(3.0, tau * 7 + sekme + 0.08)
        let adet = max(256, Int(toplamSure * sr))

        // Kısmi ton oranları: ton 0'da uyumlu (sıcak, ahşap/taş gibi yuvarlak),
        // 1'de uyumsuz (çan/metal gibi parlak).
        let uyumlu:    [Double] = [1.0, 2.00, 3.00, 4.00, 5.00, 6.30, 7.55]
        let uyumsuz:   [Double] = [1.0, 2.41, 3.86, 5.43, 6.79, 8.72, 10.40]
        let genlikler: [Double] = [1.0, 0.62, 0.42, 0.27, 0.18, 0.12, 0.08]
        let govdeKarisimi = 0.15 + 0.85 * tokluk

        // Vuruş gürültüsü: parlak "tık" bandı + alttan gelen gövde bandı.
        let vurusTau = 0.0035 + (1 - tokluk) * 0.004
        let vurusGenligi = 0.55 + (1 - tokluk) * 0.45
        let parlak = bandGecirenKatsayilar(merkez: min(perdeHz * 2.4, sr * 0.45),
                                           q: 0.9 + ton * 1.6, ornekOrani: sr)
        let govde = bandGecirenKatsayilar(merkez: min(perdeHz * 0.85, sr * 0.45),
                                          q: 0.7, ornekOrani: sr)
        let parlakAgirlik = 0.45 + 0.55 * ton
        let govdeAgirlik = 0.35 + 0.50 * (1 - ton)

        var kanallar = [[Double]](repeating: [Double](repeating: 0, count: adet),
                                  count: kanalSayisi)

        for kanal in 0..<kanalSayisi {
            // Akort kayması kanallarda ters yöne verilir: kulak bunu genişlik
            // olarak duyar.
            let yon: Double = kanal == 0 ? -1 : 1

            var kipler: [Kip] = []
            for i in 0..<uyumlu.count {
                let oran = uyumlu[i] + (uyumsuz[i] - uyumlu[i]) * ton
                let frekans = perdeHz * oran
                guard frekans < sr * 0.45 else { continue }      // Nyquist üstüne çıkma

                let kipTau = tau / (1 + Double(i) * 0.32)        // üst kipler daha çabuk söner
                let genlik = genlikler[i] * govdeKarisimi
                let kayma = 1 + yon * doku * 0.012 * (0.6 + Double(i) * 0.12)

                // Bir darbe bütün kipleri aynı fazda uyarır; ana bileşen bu
                // yüzden sıfır fazla başlar, vuruş böylece toplu ve tok gelir.
                // İkiz bileşene küçük bir faz farkı verilir ki iki bileşen
                // ilk andan itibaren birbiriyle vuruşmaya başlasın.
                kipler.append(Kip(genlik: genlik * 0.62, frekans: frekans,
                                  tau: kipTau, faz: 0, ornekOrani: sr))
                kipler.append(Kip(genlik: genlik * 0.38, frekans: frekans * kayma,
                                  tau: kipTau * 0.85, faz: Double.random(in: -0.6...0.6), ornekOrani: sr))
            }

            var px1 = 0.0, px2 = 0.0, py1 = 0.0, py2 = 0.0
            var gx1 = 0.0, gx2 = 0.0, gy1 = 0.0, gy2 = 0.0

            kanallar[kanal].withUnsafeMutableBufferPointer { cikti in
                for n in 0..<adet {
                    let t = Double(n) / sr

                    // Gürültü darbesi
                    var vurus = 0.0
                    let zarf = exp(-t / vurusTau)
                    if zarf > 0.0005 {
                        let x0 = Double.random(in: -1...1)

                        let py0 = parlak.b0 * x0 + parlak.b1 * px1 + parlak.b2 * px2
                                - parlak.a1 * py1 - parlak.a2 * py2
                        px2 = px1; px1 = x0; py2 = py1; py1 = py0

                        let gy0 = govde.b0 * x0 + govde.b1 * gx1 + govde.b2 * gx2
                                - govde.a1 * gy1 - govde.a2 * gy2
                        gx2 = gx1; gx1 = x0; gy2 = gy1; gy1 = gy0

                        vurus = (py0 * parlakAgirlik + gy0 * govdeAgirlik) * zarf * vurusGenligi
                    }

                    // Kipler
                    var toplam = 0.0
                    for j in 0..<kipler.count {
                        toplam += kipler[j].ilerle()
                    }

                    cikti[n] = vurus + toplam
                }
            }
        }

        // Sekme ve oda yansımaları: kuru sinyalin geciktirilmiş, kısılmış
        // kopyaları. Geriye doğru yazılır ki kopya kendi kendini beslemesin.
        let yansimalar: [(gecikme: Double, kazanc: Double)] = [
            (sekme, 0.34),      // tanenin ikinci değmesi
            (0.011, 0.10),      // yakın yansıma
            (0.023, 0.06)
        ]

        for kanal in 0..<kanalSayisi {
            let kanalFarki = kanal == 0 ? 1.0 : 1.18   // iki kanal aynı olmasın
            kanallar[kanal].withUnsafeMutableBufferPointer { veri in
                for yansima in yansimalar {
                    let adim = Int(yansima.gecikme * kanalFarki * sr)
                    guard adim > 0, adim < adet else { continue }
                    for n in stride(from: adet - 1, through: adim, by: -1) {
                        veri[n] += veri[n - adim] * yansima.kazanc
                    }
                }
            }
        }

        // Tepe normalizasyonu — hiçbir parametre bileşimi diğerinden orantısız
        // yüksek çalmasın diye.
        var enBuyuk = 0.000001
        for kanal in 0..<kanalSayisi {
            for n in 0..<adet { enBuyuk = max(enBuyuk, abs(kanallar[kanal][n])) }
        }
        let kazanc = (0.06 + 0.94 * kirp(p.sesSeviyesi)) / enBuyuk

        // Kapanış rampası: tampon biterken genlik yumuşakça sıfıra iner.
        // Olmazsa ses duyulur seviyedeyken kesilir ve "tık" diye kırpılır.
        let kapanis = max(1, min(adet / 8, Int(0.030 * sr)))

        var cikti = [[Float]](repeating: [Float](repeating: 0, count: adet), count: kanalSayisi)
        for kanal in 0..<kanalSayisi {
            for n in 0..<adet {
                var deger = tanh(kanallar[kanal][n] * kazanc * 1.12)
                if n >= adet - kapanis {
                    let oran = Double(adet - n) / Double(kapanis)
                    deger *= 0.5 - 0.5 * cos(Double.pi * oran)
                }
                cikti[kanal][n] = Float(deger)
            }
        }
        return cikti
    }

    /// RBJ bant geçiren filtre katsayıları (sabit tepe kazancı).
    private nonisolated static func bandGecirenKatsayilar(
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

    private nonisolated static func kirp(_ deger: Double) -> Double {
        min(max(deger, 0), 1)
    }
}

// MARK: - Parametreler

/// Tespih sesini tanımlayan değerler. Hepsi 0…1 aralığında normalize tutulur;
/// gerçek Hz / saniye karşılıklarına sentez sırasında çevrilir — böylece
/// ayarlar ekranındaki pad ve kaydırıcılar birim bilmeden çalışır.
struct SesParametreleri: Equatable {
    /// 0 pes … 1 tiz.
    var perde: Double
    /// 0 kuru/tık … 1 dolgun/çınlayan. Gövdenin **miktarı**.
    var tokluk: Double
    /// 0 sıcak/ahşap … 1 parlak/metalik. Gövdenin **rengi**.
    var ton: Double
    /// 0 tek nota … 1 geniş, kümelenmiş kipler. Gövdenin **dokusu**.
    var doku: Double
    /// 0 çok kısa … 1 uzun çınlama.
    var uzunluk: Double
    /// 0 sessiz … 1 tam seviye.
    var sesSeviyesi: Double

    init(perde: Double, tokluk: Double, ton: Double, doku: Double,
         uzunluk: Double, sesSeviyesi: Double) {
        self.perde = perde
        self.tokluk = tokluk
        self.ton = ton
        self.doku = doku
        self.uzunluk = uzunluk
        self.sesSeviyesi = sesSeviyesi
    }

    init(ayarlar: Ayarlar) {
        self.init(
            perde: ayarlar.sesPerde,
            tokluk: ayarlar.sesTokluk,
            ton: ayarlar.sesTon,
            doku: ayarlar.sesDoku,
            uzunluk: ayarlar.sesUzunluk,
            sesSeviyesi: ayarlar.sesSeviyesi
        )
    }
}

// MARK: - Hazır sesler

/// Pad ve kaydırıcıları tek dokunuşla belli bir noktaya taşıyan hazır
/// bileşimler. Ses seviyesini değiştirmezler — o, kullanıcının ayarladığı
/// genel seviyede kalır.
struct SesOnAyari: Identifiable {
    let id = UUID()
    let isim: String
    let simge: String
    let perde: Double
    let tokluk: Double
    let ton: Double
    let doku: Double
    let uzunluk: Double

    static let hepsi: [SesOnAyari] = [
        SesOnAyari(isim: "Zippo çakmağı",  simge: "flame.fill",      perde: 0.70, tokluk: 0.50, ton: 0.75, doku: 0.45, uzunluk: 0.16),
        SesOnAyari(isim: "İki taş",        simge: "mountain.2.fill", perde: 0.25, tokluk: 0.12, ton: 0.20, doku: 0.70, uzunluk: 0.10),
        SesOnAyari(isim: "Ahşap tespih",   simge: "leaf.fill",       perde: 0.40, tokluk: 0.28, ton: 0.12, doku: 0.55, uzunluk: 0.14),
        SesOnAyari(isim: "Cam bilye",      simge: "drop.fill",       perde: 0.82, tokluk: 0.65, ton: 0.88, doku: 0.30, uzunluk: 0.34),
        SesOnAyari(isim: "Deri / yumuşak", simge: "circle.dotted",   perde: 0.30, tokluk: 0.05, ton: 0.05, doku: 0.50, uzunluk: 0.06),
        SesOnAyari(isim: "Metal halka",    simge: "bell.fill",       perde: 0.78, tokluk: 0.92, ton: 1.00, doku: 0.80, uzunluk: 0.62),
    ]
}
