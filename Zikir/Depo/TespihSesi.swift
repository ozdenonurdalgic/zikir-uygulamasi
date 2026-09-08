import AVFoundation

// Sentez ana iş parçacığının dışında çalıştığı için bu iki sabit sınıfın
// içinde duramaz: sınıf `@MainActor` olduğundan static üyeleri de MainActor'a
// bağlanır ve `nonisolated` sentez fonksiyonlarından okunamaz (Swift 6'da
// derleme hatası). Dosya düzeyinde değişmez sabit olarak durmaları hem
// güvenli hem de yalın.
private let ornekOrani: Double = 44100
private let kanalSayisi = 2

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
/// farklar "vuruşma" (beating) yaratır — kulağın dolgun, canlı diye duyduğu şey
/// budur. Üstüne tane, çarpıp sekerek ikinci kez küçük bir vuruş yapar.
///
/// Motor bunların hepsini taklit eder:
///
/// 1. **Vuruş gürültüsü** — iki bant geçiren filtreden geçirilmiş kısa gürültü
///    darbesi: biri parlak "tık", diğeri alttan gelen gövde.
/// 2. **Kip kümeleri** — her kısmi ton, akordu birbirinden hafifçe kaydırılmış
///    üç bileşenden oluşur. Kayma (doku) büyüdükçe aralarındaki vuruşma
///    hızlanır ve ses tek notadan uzaklaşır; kayma sağ ve sol kanalda ters
///    yöne verildiği için stereo bir alan da doğar.
/// 3. **Uydu kipleri** — tam sayı katı olmayan ek titreşimler (cismin
///    biçiminden gelen kipler). Doku ile birlikte belirginleşirler; "tek nota"
///    hissini asıl dağıtan bunlardır.
/// 4. **Sekme** — kuru sinyalin 20–40 ms geciktirilmiş, kısılmış kopyası:
///    tanenin ikinci kez değmesi. Üstüne iki kısa oda yansıması.
///
/// ## Sönüm
///
/// Tampon, sesin gerçekten sönmesine yetecek kadar uzun tutulur (yedi zaman
/// sabiti) ve sonuna kısa bir kapanış rampası konur. Aksi hâlde ses hâlâ
/// duyulur bir genlikteyken tampon biter ve kulak bunu "kırpılmış" diye duyar.
///
/// ## Üretim sırası
///
/// Sentez ana iş parçacığının dışında yapılır ama **aynı anda yalnızca bir
/// üretim** çalışır: kaydırıcı sürüklenirken saniyede onlarca istek gelir ve
/// bunlar paralel başlatılırsa iş yığılıp önizleme dakikalarca geride kalır.
/// Yeni istek gelince eldeki üretim iptal edilir (sentez döngüsü iptali gerçek
/// zamanlı yoklar ve yarıda bırakır), sıra yalnızca **en son** parametreye
/// verilir.
@MainActor
final class TespihSesi: ObservableObject {

    static let paylasilan = TespihSesi()

    private let motor = AVAudioEngine()
    private let format: AVAudioFormat
    private var havuz: [AVAudioPlayerNode] = []
    private var havuzIndeksi = 0
    private var motorHazir = false

    private var mevcutParametreler: SesParametreleri?
    private var mevcutTampon: AVAudioPCMBuffer?

    /// Çalışan üretim (varsa) ve sırada bekleyen en son istek.
    private var uretimGorevi: Task<Void, Never>?
    private var bekleyen: (parametre: SesParametreleri, cal: Bool)?

    private init() {
        #if DEBUG
        let olcumBaslangici = CFAbsoluteTimeGetCurrent()
        defer { sureyiYaz("TespihSesi kuruldu", olcumBaslangici) }
        #endif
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
        #if DEBUG
        let olcumBaslangici = CFAbsoluteTimeGetCurrent()
        defer { sureyiYaz("TespihSesi.hazirla", olcumBaslangici) }
        #endif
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
    func guncelle(_ p: SesParametreleri, sonraCal: Bool = false) {
        if p == mevcutParametreler, mevcutTampon != nil {
            if sonraCal { cal() }
            return
        }

        mevcutParametreler = p
        bekleyen = (p, sonraCal)

        if uretimGorevi == nil {
            siradakiniUret()
        } else {
            // Eldeki üretim artık eskidi: bırakmasını söyle. Sıra, bittiğinde
            // en son parametreye geçer.
            uretimGorevi?.cancel()
        }
    }

    private func siradakiniUret() {
        guard let istek = bekleyen else {
            uretimGorevi = nil
            return
        }
        bekleyen = nil

        uretimGorevi = Task.detached(priority: .userInitiated) { [weak self] in
            let ornekler = TespihSesi.ornekleriUret(istek.parametre)
            await MainActor.run { [weak self] in
                guard let self else { return }
                // Boş dizi = üretim iptal edildi; sonucu kullanma.
                if !ornekler.isEmpty, self.mevcutParametreler == istek.parametre {
                    self.mevcutTampon = self.tamponYap(ornekler)
                    if istek.cal { self.cal() }
                }
                self.uretimGorevi = nil
                self.siradakiniUret()
            }
        }
    }

    /// Ayarlar ekranındaki pad, kaydırıcı ve hazır seslerden gelen önizleme.
    func onizle(_ p: SesParametreleri) {
        hazirla()
        guncelle(p, sonraCal: true)
    }

    /// Ekranlar açılırken çağrılır. **Ses kapalıysa motora hiç dokunulmaz**:
    /// AVAudioEngine kurmak, sekiz çalıcı düğümü bağlamak ve ses oturumunu
    /// etkinleştirmek ilk karenin çizimini bekletir. Sesi hiç kullanmayan
    /// birinin bu bedeli ödemesi için sebep yok.
    static func gerekirseHazirla(_ ayarlar: Ayarlar, zorla: Bool = false) {
        guard zorla || ayarlar.sesAcik else { return }
        // Kurulum bir sonraki tura bırakılır: ekranın ilk karesi çizilsin,
        // motor ondan sonra ayağa kalksın. İlk vuruşa kadar fazlasıyla vakit
        // var; `cal()` zaten motor hazır değilse kendisi kuruyor.
        Task { @MainActor in
            paylasilan.hazirla()
            paylasilan.guncelle(SesParametreleri(ayarlar: ayarlar))
        }
    }

    // MARK: - Çalma

    /// Her zikir vuruşunda çağrılır. Uzun sesler üst üste binebilsin diye
    /// çalıcılar arasında sırayla geçilir.
    func cal() {
        // Ses sonradan açıldıysa motor henüz kurulmamış olabilir.
        if !motorHazir { hazirla() }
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
    /// Görev iptal edilirse boş dizi döner.
    private nonisolated static func ornekleriUret(_ p: SesParametreleri) -> [[Float]] {
        let sr = ornekOrani
        let perdeHz = 150 * pow(2500.0 / 150.0, kirp(p.perde))
        let tokluk = kirp(p.tokluk)
        let ton = kirp(p.ton)
        let doku = kirp(p.doku)
        let uzunluk = kirp(p.uzunluk)

        // Gövdenin sönüm zaman sabiti ve tanenin sekme gecikmesi.
        let tau = 0.02 + uzunluk * uzunluk * 0.9            // 0,02 … 0,92 sn
        let sekme = 0.018 + (1 - tokluk) * 0.020

        // Tampon sesin sönmesine yetecek kadar uzun olmalı: yedi zaman sabiti
        // sonunda genlik binde bire iner.
        let toplamSure = min(3.0, tau * 7 + sekme + 0.08)
        let adet = max(256, Int(toplamSure * sr))

        // Kısmi ton oranları: ton 0'da uyumlu (sıcak, ahşap/taş gibi yuvarlak),
        // 1'de uyumsuz (çan/metal gibi parlak).
        let uyumlu:    [Double] = [1.0, 2.00, 3.00, 4.00, 5.00, 6.30, 7.55]
        let uyumsuz:   [Double] = [1.0, 2.41, 3.86, 5.43, 6.79, 8.72, 10.40]
        let genlikler: [Double] = [1.0, 0.62, 0.42, 0.27, 0.18, 0.12, 0.08]
        let govdeKarisimi = 0.15 + 0.85 * tokluk

        // Uydu kipleri: cismin biçiminden gelen, tam sayı katı olmayan
        // titreşimler. Yalnızca doku ile ortaya çıkarlar.
        let uyduOranlari:  [Double] = [1.37, 2.13, 3.29, 4.71, 6.11]
        let uyduGenlikleri: [Double] = [0.50, 0.38, 0.28, 0.20, 0.14]

        // Akort kayması: doku 1'de yaklaşık %4,5 — yarım sese yakın bir küme.
        // (Önceki sürümde %0,7'ydi; vuruşma dönemi sesin sönümünden uzun
        // kaldığı için kulağa hiç ulaşmıyordu.)
        let kayma = doku * 0.045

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
            if Task.isCancelled { return [] }

            // Kayma kanallarda ters yöne verilir: kulak bunu genişlik olarak duyar.
            let yon: Double = kanal == 0 ? -1 : 1

            // Kip durumları tek bir düz dizide tutulur: [re, im, cr, ci, ...].
            // Her örnekte sin() çağırmak yerine karmaşık düzlemde tek bir çarpma
            // yapılır (sayısal rezonatör); sönüm de bu çarpmanın içinden gelir.
            var durum: [Double] = []
            durum.reserveCapacity((uyumlu.count * 3 + uyduOranlari.count) * 4)

            func kipEkle(genlik: Double, frekans: Double, kipTau: Double, faz: Double) {
                guard genlik > 0.0005, frekans > 20, frekans < sr * 0.45 else { return }
                let sonum = exp(-1 / (kipTau * sr))
                let aci = 2 * Double.pi * frekans / sr
                durum.append(genlik * cos(faz))     // re
                durum.append(genlik * sin(faz))     // im
                durum.append(sonum * cos(aci))      // cr
                durum.append(sonum * sin(aci))      // ci
            }

            for i in 0..<uyumlu.count {
                let oran = uyumlu[i] + (uyumsuz[i] - uyumlu[i]) * ton
                let frekans = perdeHz * oran
                let kipTau = tau / (1 + Double(i) * 0.32)     // üst kipler daha çabuk söner
                let genlik = genlikler[i] * govdeKarisimi
                let genislik = kayma * (0.6 + Double(i) * 0.12)

                // Bir darbe bütün kipleri aynı fazda uyarır; ana bileşen bu
                // yüzden sıfır fazla başlar, vuruş toplu ve tok gelir. Yan
                // bileşenlere küçük faz farkları verilir ki daha ilk andan
                // birbirleriyle vuruşsunlar.
                kipEkle(genlik: genlik * 0.52, frekans: frekans, kipTau: kipTau, faz: 0)
                kipEkle(genlik: genlik * 0.30, frekans: frekans * (1 + yon * genislik),
                        kipTau: kipTau * 0.80, faz: Double.random(in: -0.6...0.6))
                kipEkle(genlik: genlik * 0.22, frekans: frekans * (1 - yon * genislik * 0.6),
                        kipTau: kipTau * 1.15, faz: Double.random(in: -0.6...0.6))
            }

            for i in 0..<uyduOranlari.count {
                let frekans = perdeHz * uyduOranlari[i] * (1 + yon * kayma * 0.5)
                let genlik = uyduGenlikleri[i] * doku * 0.55 * govdeKarisimi
                kipEkle(genlik: genlik, frekans: frekans,
                        kipTau: tau * 0.55 / (1 + Double(i) * 0.25),
                        faz: Double.random(in: -1.2...1.2))
            }

            var px1 = 0.0, px2 = 0.0, py1 = 0.0, py2 = 0.0
            var gx1 = 0.0, gx2 = 0.0, gy1 = 0.0, gy2 = 0.0
            var iptal = false

            durum.withUnsafeMutableBufferPointer { d in
                let kipVeri = d.count
                kanallar[kanal].withUnsafeMutableBufferPointer { cikti in
                    for n in 0..<adet {
                        // Uzun sesler yüz binlerce örnek sürüyor; iptal edilen
                        // üretim burada bırakılmazsa istekler yığılır.
                        if n & 0x0FFF == 0, Task.isCancelled { iptal = true; return }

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

                        // Kipler: her biri bir adım döner ve küçülür.
                        var toplam = 0.0
                        var j = 0
                        while j < kipVeri {
                            let re = d[j], im = d[j + 1], cr = d[j + 2], ci = d[j + 3]
                            let yeniRe = re * cr - im * ci
                            let yeniIm = re * ci + im * cr
                            d[j] = yeniRe
                            d[j + 1] = yeniIm
                            toplam += yeniIm
                            j += 4
                        }

                        cikti[n] = vurus + toplam
                    }
                }
            }

            if iptal { return [] }
        }

        if Task.isCancelled { return [] }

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
        SesOnAyari(isim: "Zippo çakmağı",  simge: "flame.fill",      perde: 0.70, tokluk: 0.50, ton: 0.75, doku: 0.35, uzunluk: 0.16),
        SesOnAyari(isim: "İki taş",        simge: "mountain.2.fill", perde: 0.25, tokluk: 0.12, ton: 0.20, doku: 0.65, uzunluk: 0.10),
        SesOnAyari(isim: "Ahşap tespih",   simge: "leaf.fill",       perde: 0.40, tokluk: 0.28, ton: 0.12, doku: 0.45, uzunluk: 0.14),
        SesOnAyari(isim: "Cam bilye",      simge: "drop.fill",       perde: 0.82, tokluk: 0.65, ton: 0.88, doku: 0.20, uzunluk: 0.34),
        SesOnAyari(isim: "Deri / yumuşak", simge: "circle.dotted",   perde: 0.30, tokluk: 0.05, ton: 0.05, doku: 0.40, uzunluk: 0.06),
        SesOnAyari(isim: "Metal halka",    simge: "bell.fill",       perde: 0.78, tokluk: 0.92, ton: 1.00, doku: 0.75, uzunluk: 0.62),
    ]
}
