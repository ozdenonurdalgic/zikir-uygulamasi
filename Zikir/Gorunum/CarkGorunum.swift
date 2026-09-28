import SwiftUI
import UIKit

// MARK: - Çark motoru

/// Ağır taş çarkın fiziği.
///
/// Çark hafif bir volan değil, **ağır bir taş**: döndürmek çaba istesin, zikir
/// savurup geçilen bir şey değil, ağır ağır itilen bir hareket olsun. Çevresi
/// 11 kalın dişe bölünmüş; her diş bir zikir.
///
/// Ağırlık dört şeyden geliyor:
///
/// * **Parmak taşı doğrudan sürüklemez.** Parmakla taş arasında görünmez bir
///   yay var (`yay`, `yaySonumu`): taş parmağı gecikerek, ağır ağır izler.
///   Parmak taşın çok önüne geçerse (`kaymaPayi`) kayar — taşı istediğin
///   kadar hızlı çeviremezsin.
/// * **Kalkış direnci.** Duran taş yay belli bir gerilmeyi (`kopmaGerilmesi`)
///   aşana kadar kıpırdamaz, sonra yerinden kopar. Hafif bir dokunuş taşı
///   oynatmaz.
/// * **Yüksek sürtünme.** Parmak kalkınca savrulma yok; taş en fazla bir iki
///   diş gidip durur.
/// * **Diş kuyuları.** Taş her zaman bir dişin ortasına oturur
///   (`-kuyu · sin(N·açı)`); iki diş arasında durmaz.
/// * **Bir hamle, bir diş.** Parmak değdiği andan itibaren taş en fazla bir
///   diş ilerleyebilir. Diş geçildiği anda taş o dişin ortasına kilitlenir;
///   ikinci diş için parmağın kalkıp yeniden değmesi gerekir. Zikir böylece
///   savrulup geçilen bir sayı değil, her biri ayrı bir itiş olur.
///
/// Bütün katsayılar kullanıcının seçtiği `agirlik`tan (0 hafif … 1 ağır)
/// türetiliyor. Değerler `arac/tas_sim.py`'deki simülasyonla ayarlandı:
/// varsayılan ağırlıkta ekranı boydan boya bir kaydırış taşı ~2 diş döndürür.
@MainActor
final class CarkMotoru: ObservableObject {

    /// Çevredeki diş sayısı — her diş bir zikir.
    static let disSayisi = 11
    static var adim: Double { 2 * .pi / Double(disSayisi) }
    static let enYuksekHiz: Double = 9

    /// 0 hafif … 1 ağır.
    var agirlik: Double = 0.6

    private var yay: Double { 60 - 42 * agirlik }
    private var yaySonumu: Double { (1.0 + 0.8 * agirlik) * sqrt(yay) }
    private var kopmaGerilmesi: Double { 0.06 + 0.30 * agirlik }
    private var kaymaPayi: Double { kopmaGerilmesi + 0.7 }
    private var kuru: Double { 1.2 + 2.8 * agirlik }
    private var viskoz: Double { 1.0 + 2.0 * agirlik }
    private var kuyu: Double { 5 + 3 * agirlik }
    /// Taşın bir kuyuya yakalandığı hız.
    private var yakalanmaHizi: Double { 2 * sqrt(kuyu / Double(Self.disSayisi)) }
    private static let oturmaSonumu: Double = 20

    @Published private(set) var aci: Double = 0        // radyan
    @Published private(set) var hiz: Double = 0        // rad/sn
    @Published private(set) var parmakta = false

    /// Bir diş geçtiğinde çağrılır: `+1` ileri, `-1` geri.
    var disGecti: ((Int) -> Void)?
    /// Duran taş parmakla yerinden koptu — itmeye başlandığı an.
    var kalkti: (() -> Void)?
    /// Diş geçildikten sonra taş yeni dişin ortasına oturdu.
    var oturdu: (() -> Void)?

    private var oturmaBekleniyor = false

    private var hedef: Double = 0
    /// Bu hamlede taşın gidebileceği açı aralığı (bkz. "Bir hamle, bir diş").
    private var altSinir = -Double.infinity
    private var ustSinir = Double.infinity
    private var durgunSure: Double = 1
    private var kaynak: DispatchSourceTimer?
    private var sonAn = Date()
    private var sonDis = 0

    /// Sayım sınırları kuyuların **arasında**: taş bir kuyunun dibinde
    /// sallanarak otururken aynı dişi ileri-geri saymasın.
    private var disIndeksi: Int { Int(floor(aci / Self.adim + 0.5)) }

    // MARK: Yaşam döngüsü

    func baslat() {
        durdur()
        sonAn = Date()
        sonDis = disIndeksi
        hedef = aci
        let yeni = DispatchSource.makeTimerSource(queue: .main)
        // 90 Hz: ekran 60 ya da 120 Hz olsun, fizik ikisinde de akıcı kalsın.
        yeni.schedule(deadline: .now(), repeating: 1.0 / 90.0, leeway: .milliseconds(1))
        yeni.setEventHandler { [weak self] in
            Task { @MainActor in self?.ilerle() }
        }
        yeni.resume()
        kaynak = yeni
    }

    func durdur() {
        kaynak?.cancel()
        kaynak = nil
    }

    // MARK: Parmak

    /// Parmak değdi. Dönen taşı durdurmaz; yay onu parmağa doğru frenler.
    func kavra() {
        parmakta = true
        hedef = aci
        // Yeni hamle: bulunulan dişten bir ileri ya da bir geri gidilebilir.
        let orta = Double(disIndeksi) * Self.adim
        altSinir = orta - Self.adim
        ustSinir = orta + Self.adim
    }

    /// Parmak sürüklendi. `deltaAci` radyan, ileri yönü pozitif.
    func surukle(_ deltaAci: Double) {
        hedef += deltaAci
        hedef = min(max(hedef, aci - kaymaPayi), aci + kaymaPayi)
    }

    /// Parmak kalktı; taş kendi hızıyla devam edip sürtünmeyle durur.
    func birak() {
        parmakta = false
    }

    func sifirla() {
        hiz = 0
        parmakta = false
        hedef = aci
    }

    // MARK: Adım

    private func ilerle() {
        let simdi = Date()
        let dt = min(simdi.timeIntervalSince(sonAn), 1.0 / 20.0)
        sonAn = simdi
        guard dt > 0 else { return }

        var ivme = 0.0
        if parmakta {
            let gerilme = hedef - aci
            if durgunSure > 0.15 {
                // Duran taş yerinden kopmadı: hiçbir şey kıpırdamaz.
                if abs(gerilme) < kopmaGerilmesi { return }
                kalkti?()
            }
            ivme += yay * gerilme - yaySonumu * hiz
        }
        ivme -= kuyu * sin(Double(Self.disSayisi) * aci)
        ivme -= viskoz * hiz
        hiz += ivme * dt

        // Kuru sürtünme. Parmaksızken yavaşladıkça söner ki taş bir tümseğin
        // üstünde asılı kalmasın, kuyusuna kadar yuvarlansın.
        let kuruAzalma = kuru * dt * (parmakta ? 1 : min(1, abs(hiz) / 0.6))
        if abs(hiz) <= kuruAzalma {
            hiz = 0
        } else {
            hiz -= kuruAzalma * (hiz > 0 ? 1 : -1)
        }

        // Gres: kuyuya yakalandıktan sonra salınımı bir iki sallanışta oturtur.
        let esik = 1.2 * yakalanmaHizi
        if !parmakta, abs(hiz) < esik {
            hiz -= Self.oturmaSonumu * (1 - abs(hiz) / esik) * hiz * dt
        }

        hiz = min(max(hiz, -Self.enYuksekHiz), Self.enYuksekHiz)
        durgunSure = abs(hiz) < 0.05 ? durgunSure + dt : 0
        oturduMu()
        guard hiz != 0 else { return }
        aci += hiz * dt

        // Hamle sınırına dayanan taş orada durur.
        if aci > ustSinir { aci = ustSinir; if hiz > 0 { hiz = 0 } }
        if aci < altSinir { aci = altSinir; if hiz < 0 { hiz = 0 } }
        disleriIsle()
    }

    /// Diş geçildikten sonra taş dişin ortasına vardı ve durdu mu.
    private func oturduMu() {
        guard oturmaBekleniyor, abs(hiz) < 0.3,
              abs(aci - Double(disIndeksi) * Self.adim) < 0.03 else { return }
        oturmaBekleniyor = false
        oturdu?()
    }

    /// Geçilen her dişi tek tek haber verir.
    private func disleriIsle() {
        let yeniDis = disIndeksi
        guard yeniDis != sonDis else { return }
        let yon = yeniDis > sonDis ? 1 : -1
        while sonDis != yeniDis {
            sonDis += yon
            disGecti?(yon)
        }
        oturmaBekleniyor = true
        // Diş geçildi: taş bu dişin ortasına kadar gidebilir, geri dönemez.
        // Sınırlar bir sonraki `kavra`ya kadar böyle kalır.
        let orta = Double(yeniDis) * Self.adim
        let ara = orta - Double(yon) * Self.adim / 2 + Double(yon) * 0.001
        altSinir = min(orta, ara)
        ustSinir = max(orta, ara)
    }
}

// MARK: - Basınca duyarlı sürükleme

/// Parmağın **bastırma gücünü** de bildiren sürükleme alanı.
///
/// SwiftUI'nin `DragGesture`'ı basınç vermez; bunun için UIKit'e inmek gerekiyor.
///
/// ## Basınç iki yoldan ölçülür
///
/// 1. **3D Touch** (`UITouch.force`) — yalnızca iPhone 6s … XS'te gerçek bir
///    kuvvet sensörü vardı. Sonraki modellerde donanım kaldırıldı.
/// 2. **Temas alanı** (`UITouch.majorRadius`) — parmak bastırıldıkça yayılır,
///    değdiği elips büyür. Kuvvet sensörü olmayan cihazlarda kullanılan
///    yöntem budur; sensör kadar kesin değil ama hafif dokunuşla bastırmayı
///    ayırt etmeye yeter.
///
/// Cihazda hangisi varsa o kullanılır; ikisi de yoksa basınç 0,5 kabul edilir
/// ve hızı yalnızca savuruş belirler.
struct BasincliAlan: UIViewRepresentable {

    var basti: (CGFloat) -> Void
    /// (bu karedeki dikey fark, toplam dikey yer değiştirme, basınç 0…1)
    var hareket: (CGFloat, CGFloat, CGFloat) -> Void
    /// (dikey hız punto/sn, basınç 0…1)
    var birakti: (CGFloat, CGFloat) -> Void
    var uzunBasti: () -> Void
    /// Parmak basılı ve henüz kaymadı mı — çıkış halkasını doldurmak için.
    var basmaDurumu: (Bool) -> Void
    var uzunBasmaSuresi: TimeInterval = 0.9

    func makeUIView(context: Context) -> Alan {
        let alan = Alan()
        alan.basti = basti
        alan.hareket = hareket
        alan.birakti = birakti
        alan.uzunBasti = uzunBasti
        alan.basmaDurumu = basmaDurumu
        alan.uzunBasmaSuresi = uzunBasmaSuresi
        alan.isMultipleTouchEnabled = false
        alan.backgroundColor = .clear
        return alan
    }

    func updateUIView(_ uiView: Alan, context: Context) {
        uiView.basti = basti
        uiView.hareket = hareket
        uiView.birakti = birakti
        uiView.uzunBasti = uzunBasti
        uiView.basmaDurumu = basmaDurumu
    }

    final class Alan: UIView {
        var basti: ((CGFloat) -> Void)?
        var hareket: ((CGFloat, CGFloat, CGFloat) -> Void)?
        var birakti: ((CGFloat, CGFloat) -> Void)?
        var uzunBasti: (() -> Void)?
        var basmaDurumu: ((Bool) -> Void)?
        var uzunBasmaSuresi: TimeInterval = 0.9

        private var baslangic: CGPoint = .zero
        private var sonNokta: CGPoint = .zero
        /// Hız için son birkaç örnek; tek fark üzerinden hesaplamak gürültülü olur.
        private var ornekler: [(y: CGFloat, an: TimeInterval)] = []
        private var uzunBasmaGorevi: DispatchWorkItem?
        private var kaydi = false

        private func basinc(_ dokunus: UITouch) -> CGFloat {
            if dokunus.maximumPossibleForce > 0 {
                return min(max(dokunus.force / dokunus.maximumPossibleForce, 0), 1)
            }
            let r = dokunus.majorRadius
            guard r > 0 else { return 0.5 }
            // Tipik dokunuş 8–30 punto arasında bir elips bırakır.
            return min(max((r - 8) / 22, 0), 1)
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let d = touches.first else { return }
            baslangic = d.location(in: self)
            sonNokta = baslangic
            ornekler = [(baslangic.y, d.timestamp)]
            kaydi = false
            basti?(basinc(d))
            basmaDurumu?(true)

            let gorev = DispatchWorkItem { [weak self] in
                guard let self, !self.kaydi else { return }
                self.uzunBasti?()
            }
            uzunBasmaGorevi?.cancel()
            uzunBasmaGorevi = gorev
            DispatchQueue.main.asyncAfter(deadline: .now() + uzunBasmaSuresi, execute: gorev)
        }

        override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
            guard let d = touches.first else { return }
            let nokta = d.location(in: self)
            let fark = nokta.y - sonNokta.y
            sonNokta = nokta

            ornekler.append((nokta.y, d.timestamp))
            if ornekler.count > 6 { ornekler.removeFirst() }
            // Tolerans bilerek geniş: parmak basılı tutulurken azıcık oynar,
            // 18 punto çok dardı ve çıkış hareketi çoğu zaman iptal oluyordu.
            if abs(nokta.y - baslangic.y) > 30 || abs(nokta.x - baslangic.x) > 30 {
                if !kaydi { basmaDurumu?(false) }
                kaydi = true
                uzunBasmaGorevi?.cancel()
            }
            hareket?(fark, nokta.y - baslangic.y, basinc(d))
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            uzunBasmaGorevi?.cancel()
            basmaDurumu?(false)
            guard let d = touches.first else { return }
            var hiz: CGFloat = 0
            if let ilk = ornekler.first, let son = ornekler.last {
                let sure = son.an - ilk.an
                if sure > 0.004 { hiz = (son.y - ilk.y) / CGFloat(sure) }
            }
            birakti?(hiz, basinc(d))
            ornekler = []
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
            uzunBasmaGorevi?.cancel()
            basmaDurumu?(false)
            birakti?(0, 0.5)
            ornekler = []
        }
    }
}

// MARK: - Çark ekranı

/// Çark modu: fare tekerleğine **çok yakından** bakılıyor. Silindir ekranı
/// boydan boya kaplar; kaburgalar yatay çizgiler hâlinde görünür ve çark
/// döndükçe yukarı-aşağı akar.
///
/// ## Neden kaburgalar üstte ve altta sıklaşıyor
///
/// Yüzeydeki kaburgalar silindirin çevresine **eşit açılarla** dizilidir. Yandan
/// bakınca her biri ekranda `y = R · sin(açı)` noktasına düşer. Ortada (açı ≈ 0)
/// sinüsün eğimi en büyüktür, aralar açılır; kenara doğru (açı → ±90°) eğim
/// sıfıra iner ve çizgiler birbirine yaklaşıp kaybolur. Silindiri silindir gibi
/// gösteren şey bu sıkışmadır — eşit aralıklı çizgilerle çizilseydi düz bir
/// tarak gibi görünürdü. Kaburganın parlaklığı ve kalınlığı da `cos(açı)` ile
/// söner: dik bakılan yüzey aydınlık, kenara kaçan yüzey karanlık ve incedir.
struct CarkGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @Environment(\.scenePhase) private var asama
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var cark = CarkMotoru()

    let kaynak: ZenKaynagi

    init(kaynak: ZenKaynagi = .zikir) {
        self.kaynak = kaynak
    }

    /// Ekrandaki sürüklemeyi açıya çeviren yarıçap (punto).
    private static let surukleYaricapi: Double = 150
    /// Ekrandan çıkmak için basılı tutma süresi.
    private static let cikisSuresi: TimeInterval = 0.9

    @State private var cikiliyor = false
    @State private var basiliTutuluyor = false
    @State private var ipucuGoster = true
    @State private var zikirSeciciAcik = false
    @State private var metinSayfasiAcik = false
    @State private var tasAyarAcik = false
    @State private var sonTitresim = Date.distantPast
    @State private var surtunmeCaliyor = false
    @State private var sonSurtunme = Date.distantPast
    /// Geçilen dişin sonucu; titreşimi taş yerine oturunca çalınır.
    @State private var bekleyenVurus: (sonuc: VurusSonucu?, ileri: Bool)?
    @State private var sonSes = Date.distantPast

    private var zikir: Zikir { depo.seciliZikir }
    private var adim: VirdAdimi? { depo.virdAdimi }

    private var sayi: Int {
        kaynak == .vird ? depo.virdDurumu.adimSayaci : depo.sayac(zikir.id)
    }

    /// Sayının altındaki satır: zikirde devir (ayardan kapatılabilir),
    /// virdde adımın adedi.
    private var devirSatiri: String? {
        guard hedef > 0 else { return nil }
        if kaynak == .vird { return "/ \(hedef)" }
        return depo.ayarlar.devirGoster ? zikir.devirSatiri(sayi) : nil
    }

    private var hedef: Int {
        kaynak == .vird ? (adim?.adet ?? 0) : zikir.hedef
    }

    /// Vird adımının bağlı olduğu zikir: sûre adımlarında tam okunuş ve meal
    /// oradan gelir, adımın kendi metni kısa addır.
    private var adimZikri: Zikir? { adim?.zikirID.flatMap { depo.zikir($0) } }

    private var arapca: String {
        kaynak == .vird ? (adim?.arapca ?? "") : zikir.arapca
    }

    private var okunus: String {
        guard kaynak == .vird else { return zikir.gosterilecekOkunus }
        if let tam = adimZikri?.okunusTam, !tam.isEmpty { return tam }
        return adim?.okunus ?? ""
    }

    private var anlam: String {
        guard kaynak == .vird else { return zikir.gosterilecekAnlam }
        if let m = adimZikri?.meal, !m.isEmpty { return m }
        return adim?.anlam ?? ""
    }

    var body: some View {
        ZStack {
            carkKatmani.ignoresSafeArea()

            BasincliAlan(
                basti: { _ in cark.kavra() },
                hareket: { fark, _, _ in cark.surukle(-Double(fark) / Self.surukleYaricapi) },
                birakti: { _, _ in cark.birak() },
                uzunBasti: { cik() },
                basmaDurumu: { acik in basiliTutuluyor = acik },
                uzunBasmaSuresi: Self.cikisSuresi
            )
            .ignoresSafeArea()

            metinKatmani.allowsHitTesting(false)
            cikisHalkasi.allowsHitTesting(false)
            ustCubuk
            ipucuKatmani.allowsHitTesting(false)
        }
        .fonSesi()
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .sheet(isPresented: $zikirSeciciAcik) {
            ZikirSeciciGorunum { secilen in
                depo.seciliZikirID = secilen.id
                Haptik.paylasilan.secim()
            }
        }
        .sheet(isPresented: $tasAyarAcik) { TasAyarSayfasi() }
        .sheet(isPresented: $metinSayfasiAcik) {
            CarkMetinSayfasi(arapca: arapca, okunus: okunus, anlam: anlam)
                .environmentObject(depo)
                .environment(\.tema, depo.ayarlar.tema)
        }
        .onAppear {
            if kaynak == .vird { depo.virdiHazirla() }
            Haptik.paylasilan.hazirla()
            if depo.ayarlar.carkSesi != .kapali {
                StokSesCalar.paylasilan.hazirla(depo.ayarlar.carkSesi, sesSeviyesi: depo.ayarlar.sesSeviyesi)
            }
            cark.agirlik = depo.ayarlar.carkAgirligi
            cark.disGecti = { yon in say(yon) }
            cark.kalkti = { kalkisTitresimi() }
            cark.oturdu = { oturmaTitresimi() }
            cark.baslat()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            cark.durdur()
            Haptik.paylasilan.dalgaBitir()
            UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
            depo.kaydetHemen()
        }
        .onChange(of: asama) { _, yeni in
            if yeni != .active { cark.sifirla() }
        }
        .onChange(of: depo.ayarlar.carkAgirligi) { _, yeni in cark.agirlik = yeni }
        .onChange(of: cark.hiz) { _, yeni in surtunmeGuncelle(yeni) }
        .task {
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            withAnimation(.easeOut(duration: 0.8)) { ipucuGoster = false }
        }
    }

    // MARK: - Sayım

    private func say(_ yon: Int) {
        let sonuc: VurusSonucu?
        if yon > 0 {
            switch kaynak {
            case .zikir:
                sonuc = depo.artir(zikir)
            case .vird:
                guard !depo.virdDurumu.tamamlandi,
                      let adim, depo.virdDurumu.adimSayaci < adim.adet else { return }
                sonuc = depo.virdArtir()
            }
        } else {
            switch kaynak {
            case .zikir: _ = depo.azalt(zikir)
            case .vird:  _ = depo.virdAzalt()
            }
            sonuc = nil
        }

        if kaynak == .vird, sonuc == .hedef { depo.virdSonraki() }
        geriBildirim(sonuc: sonuc, ileri: yon > 0)
    }

    // Titreşim üç anda gelir:
    // 1. İtmeye başlandığı an (taş yerinden koptu) — orta bir vuruş.
    // 2. Taş dönerken — kesintisiz, alçak bir uğultu; şiddeti dönme hızını
    //    izler (Haptik'in sürekli titreşimi, zen dalgasıyla aynı yol).
    // 3. Taş yeni dişin yerine oturduğu an — en güçlü vuruş (ya da doruk /
    //    devir sonu deseni). Sayı dişin ortasını geçerken artar ama
    //    ağırlığı veren darbe, taş yerine oturunca hissedilir.
    // Titreşim ayarı kapalıysa hiçbiri çalınmaz.
    private var titresimAcik: Bool { depo.ayarlar.vurusTitresimi != .kapali }

    private func kalkisTitresimi() {
        guard titresimAcik else { return }
        sonTitresim = Date()
        Haptik.paylasilan.vurus(.orta)
    }

    /// Taşın hızı her değiştiğinde. Durunca susar; dönerken yavaşta hafif,
    /// hızlandıkça biraz daha dolgun — ama hep "hafif hafif", yerine oturma
    /// vuruşunu bastırmayacak kadar.
    private func surtunmeGuncelle(_ hiz: Double) {
        let h = abs(hiz)
        guard titresimAcik, h >= 0.05 else {
            if surtunmeCaliyor {
                Haptik.paylasilan.dalgaBitir()
                surtunmeCaliyor = false
            }
            return
        }
        if !surtunmeCaliyor {
            Haptik.paylasilan.dalgaBasla()
            surtunmeCaliyor = true
        }
        let simdi = Date()
        guard simdi.timeIntervalSince(sonSurtunme) > 0.033 else { return }
        sonSurtunme = simdi
        Haptik.paylasilan.dalgaSeviyesi(min(0.55, 0.12 + 0.2 * h))
    }

    private func oturmaTitresimi() {
        guard let bekleyen = bekleyenVurus else { return }
        bekleyenVurus = nil
        guard titresimAcik else { return }
        sonTitresim = Date()
        switch bekleyen.sonuc {
        case .doruk: Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
        case .hedef: Haptik.paylasilan.hedefTamamlandi()
        default:
            if bekleyen.ileri { Haptik.paylasilan.vurus(.sarsici) } else { Haptik.paylasilan.geriVurus(.sarsici) }
        }
    }

    /// Sayılan dişin geri bildirimi: titreşim taş yerine oturunca
    /// (`oturmaTitresimi`), ses hemen — dişten dişe kayarken çıkan sürtünme.
    private func geriBildirim(sonuc: VurusSonucu?, ileri: Bool) {
        let simdi = Date()
        bekleyenVurus = (sonuc, ileri)

        // Taş sesi: dişten dişe kayarken çıkan sürtünme. Yavaş itişte
        // kısık, hızlandıkça dolgun.
        let ses = depo.ayarlar.carkSesi
        if ses != .kapali, simdi.timeIntervalSince(sonSes) > 0.06 {
            sonSes = simdi
            let guc = 0.55 + 0.45 * min(abs(cark.hiz) / 3, 1)
            StokSesCalar.paylasilan.cal(ses, sesSeviyesi: depo.ayarlar.sesSeviyesi * guc)
        }
    }

    private func cik() {
        guard !cikiliyor else { return }
        cikiliyor = true
        cark.sifirla()
        Haptik.paylasilan.secim()
        depo.kaydetHemen()
        kapat()
    }

    // MARK: - Çizim

    /// Metalin **ışığı**: saf beyaz değil, tema vurgusuna çalan bir ak.
    ///
    /// Saf beyaz parlama çarkı temadan koparıyordu — yeşil bir temada bile
    /// gri bir makine parçası gibi duruyordu. Metal, üstüne düşen ışığı kendi
    /// rengiyle boyar; burada da parlamanın çekirdeği ak, halesi vurgu rengi.
    private var metalIsik: Color { tema.vurgu }

    private var carkKatmani: some View {
        Canvas { ctx, boyut in
            let W = boyut.width
            let H = boyut.height
            let merkezY = H / 2
            // Silindirin görünen yarı yüksekliği: ekranın çoğunu kaplasın.
            let R = H * 0.46
            let govde = CGRect(x: 0, y: merkezY - R, width: W, height: R * 2)

            // Işık merkezin biraz **üstünde** parlar: ışık yukarıdan gelir.
            // Tam ortada parlasaydı ışık kaynağı tam karşıda demek olurdu ve
            // yüzey yassı görünürdü.
            let parlakY = merkezY - R * 0.28

            // Çark hızlandıkça kontrast söner: dönen tekerlek bulanıklaşır.
            let bulanik = min(abs(cark.hiz) / 18, 1)
            let netlik = 1 - 0.55 * bulanik

            // 1) Gövde: tamamen temadan türeyen metalik geçiş. Vurgu rengi
            //    metalin rengi, zemin ise kenarın karanlığı.
            ctx.fill(
                Path(govde),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: tema.zemin, location: 0.00),
                        .init(color: tema.dolgu.opacity(0.45), location: 0.09),
                        .init(color: tema.dolgu, location: 0.22),
                        .init(color: tema.kart, location: 0.36),
                        .init(color: tema.kart, location: 0.54),
                        .init(color: tema.dolgu, location: 0.72),
                        .init(color: tema.dolgu.opacity(0.45), location: 0.90),
                        .init(color: tema.zemin, location: 1.00),
                    ]),
                    startPoint: CGPoint(x: 0, y: govde.minY),
                    endPoint: CGPoint(x: 0, y: govde.maxY)
                )
            )

            // 2) Metalin cilası: vurgu renginden bir kat. Düz gri bir silindir
            //    temadan kopuk duruyordu.
            ctx.fill(
                Path(govde),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: metalIsik.opacity(0.00), location: 0.00),
                        .init(color: metalIsik.opacity(0.10), location: 0.18),
                        .init(color: metalIsik.opacity(0.26), location: 0.36),
                        .init(color: metalIsik.opacity(0.14), location: 0.58),
                        .init(color: metalIsik.opacity(0.05), location: 0.80),
                        .init(color: metalIsik.opacity(0.00), location: 1.00),
                    ]),
                    startPoint: CGPoint(x: 0, y: govde.minY),
                    endPoint: CGPoint(x: 0, y: govde.maxY)
                )
            )

            // 3) Parlama. Metali mattan ayıran şey parlamanın **keskinliği**:
            //    mat yüzeyde ışık geniş ve yayvan, metalde dar ve sert bir
            //    çekirdek + çevresinde solgun bir hale olur. Bu yüzden tek
            //    bant değil iki bant: geniş yumuşak hale, üstünde ince sert
            //    çekirdek.
            let hale = CGRect(x: 0, y: parlakY - R * 0.50, width: W, height: R * 1.00)
            ctx.fill(
                Path(hale),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: metalIsik.opacity(0.00), location: 0.0),
                        .init(color: metalIsik.opacity(0.16), location: 0.5),
                        .init(color: metalIsik.opacity(0.00), location: 1.0),
                    ]),
                    startPoint: CGPoint(x: 0, y: hale.minY),
                    endPoint: CGPoint(x: 0, y: hale.maxY)
                )
            )

            let cekirdek = CGRect(x: 0, y: parlakY - R * 0.11, width: W, height: R * 0.22)
            ctx.fill(
                Path(cekirdek),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: .white.opacity(0.00), location: 0.00),
                        .init(color: .white.opacity(0.26), location: 0.45),
                        .init(color: .white.opacity(0.30), location: 0.52),
                        .init(color: .white.opacity(0.00), location: 1.00),
                    ]),
                    startPoint: CGPoint(x: 0, y: cekirdek.minY),
                    endPoint: CGPoint(x: 0, y: cekirdek.maxY)
                )
            )

            // 4) Kaçış kenarı (Fresnel): metal, ufka kaçarken tam kararmadan
            //    önce ince bir hat hâlinde parlar. Bu ayrıntı olmadan silindir
            //    kenarlarda kauçuk gibi sönük duruyor.
            for ust in [true, false] {
                let y = ust ? govde.minY + R * 0.10 : govde.maxY - R * 0.13
                let kalinlik = R * 0.05
                let kutu = CGRect(x: 0, y: y - kalinlik / 2, width: W, height: kalinlik)
                ctx.fill(
                    Path(kutu),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: metalIsik.opacity(0.00), location: 0.0),
                            .init(color: metalIsik.opacity(ust ? 0.30 : 0.18), location: 0.5),
                            .init(color: metalIsik.opacity(0.00), location: 1.0),
                        ]),
                        startPoint: CGPoint(x: 0, y: kutu.minY),
                        endPoint: CGPoint(x: 0, y: kutu.maxY)
                    )
                )
            }

            // 5) Dişler. Aralarındaki boşluk neredeyse siyah, diş yüzeyi ise
            //    ışığı tutan kalın bir blok. Önce bütün silindir karartılır
            //    (diş araları), sonra diş yüzeyleri üstüne aydınlık çizilir.
            ctx.fill(Path(govde), with: .color(tema.zemin.opacity(0.62)))

            let adimAci = CarkMotoru.adim
            let ilk = Int(floor((cark.aci - .pi / 2) / adimAci)) - 1
            let son = Int(ceil((cark.aci + .pi / 2) / adimAci)) + 1
            // Dişin kapladığı pay: kalanı boşluktur. Taş çarkta dişler kalın ve
            // aralar dar — 11 iri blok, ağırlığı gözle de hissettirsin.
            let disPayi = 0.70

            for i in ilk...son {
                let orta = Double(i) * adimAci - cark.aci
                guard abs(orta) < .pi / 2 else { continue }
                let egim = cos(orta)                       // 1 ortada, 0 kenarda
                guard egim > 0.015 else { continue }

                let yariAcik = adimAci * 0.5 * disPayi
                let a1 = max(orta - yariAcik, -Double.pi / 2 + 0.0005)
                let a2 = min(orta + yariAcik,  Double.pi / 2 - 0.0005)
                let y1 = merkezY + R * CGFloat(sin(a1))
                let y2 = merkezY + R * CGFloat(sin(a2))
                let yukseklik = max(y2 - y1, 0.6)

                // Parlama şeridine yakın diş daha aydınlık. Üs 9: metalde
                // parlama mat yüzeydekinden dar bir alana toplanır.
                let uzaklik = abs((y1 + y2) / 2 - parlakY) / max(R, 1)
                let parlama = exp(-Double(uzaklik * uzaklik) * 9)
                let aydinlik = (0.26 + 0.62 * parlama) * egim * netlik

                // Diş yüzeyi: üstü ışığa dönük, ortası metalin kendi rengi,
                // altı gölge. Metal izlenimini veren şey bu üç kademeli
                // geçişin sertliği — tek renk olsaydı düz bir şerit olurdu.
                let yuz = CGRect(x: 0, y: y1, width: W, height: yukseklik)
                ctx.fill(
                    Path(yuz),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: tema.metin.opacity(aydinlik * 0.34), location: 0.00),
                            .init(color: metalIsik.opacity(aydinlik * 0.42), location: 0.30),
                            .init(color: tema.metin.opacity(aydinlik * 0.12), location: 0.62),
                            .init(color: tema.zemin.opacity(0.30 * egim), location: 1.00),
                        ]),
                        startPoint: CGPoint(x: 0, y: yuz.minY),
                        endPoint: CGPoint(x: 0, y: yuz.maxY)
                    )
                )

                // Üst pah: dişin kenarındaki keskin ışık — dişleri birbirinden
                // ayıran en belirgin ayrıntı. Metalde bu hat serttir, bu
                // yüzden ak çekirdek ayrıca vurgu rengiyle çevrelenir.
                let pah = max(0.6, min(2.4, yukseklik * 0.17))
                ctx.fill(
                    Path(CGRect(x: 0, y: y1, width: W, height: pah)),
                    with: .color(.white.opacity((0.12 + 0.42 * parlama) * egim * netlik))
                )
                ctx.fill(
                    Path(CGRect(x: 0, y: y1 + pah, width: W, height: pah * 0.8)),
                    with: .color(metalIsik.opacity((0.10 + 0.28 * parlama) * egim * netlik))
                )

                // Dişin dibindeki gölge: boşluğa düşen karanlık.
                ctx.fill(
                    Path(CGRect(x: 0, y: y2 - pah * 0.8, width: W, height: pah * 0.8)),
                    with: .color(tema.zemin.opacity(0.55 * egim))
                )

                // Yıpranma izleri: yüzeydeki çizikler. Kaynakları dişin kendi
                // indeksinden türetildiği için çarkla birlikte dönerler,
                // ekranda sabit durmazlar. Metalde çizik, mat yüzeydekinin
                // aksine ışığı yakalayıp parlar.
                if yukseklik > 6, netlik > 0.5 {
                    let tohum = abs(i &* 2654435761)
                    for c in 0..<3 {
                        let k = (tohum >> (c * 5)) & 0xFF
                        let oran = CGFloat(k) / 255
                        let cx = W * oran
                        let genislik = W * (0.06 + 0.12 * CGFloat((k % 7)) / 7)
                        let cy = y1 + yukseklik * (0.25 + 0.5 * CGFloat((k % 5)) / 5)
                        ctx.fill(
                            Path(CGRect(x: cx - genislik / 2, y: cy,
                                        width: genislik, height: max(0.5, pah * 0.35))),
                            with: .color(.white.opacity(0.07 * CGFloat(parlama) * egim * netlik))
                        )
                    }
                }
            }

            // 6) Kenarlar: silindirin ufka kaçtığı yer iyice kararsın.
            for (ust, yer) in [(true, govde.minY), (false, govde.maxY)] {
                let yukseklik = R * 0.40
                let kutu = CGRect(x: 0, y: ust ? yer : yer - yukseklik,
                                  width: W, height: yukseklik)
                ctx.fill(
                    Path(kutu),
                    with: .linearGradient(
                        Gradient(colors: ust
                                 ? [tema.zemin, tema.zemin.opacity(0)]
                                 : [tema.zemin.opacity(0), tema.zemin]),
                        startPoint: CGPoint(x: 0, y: kutu.minY),
                        endPoint: CGPoint(x: 0, y: kutu.maxY)
                    )
                )
            }

            // 7) Tekerleğin yan yanakları: en solda ve en sağda koyu şerit.
            //    Tekerleğin bir genişliği olduğunu söyleyen tek ipucu bu.
            let yanak = W * 0.05
            for x in [CGFloat(0), W - yanak] {
                ctx.fill(
                    Path(CGRect(x: x, y: govde.minY, width: yanak, height: govde.height)),
                    with: .linearGradient(
                        Gradient(colors: x == 0
                                 ? [tema.zemin.opacity(0.6), tema.zemin.opacity(0)]
                                 : [tema.zemin.opacity(0), tema.zemin.opacity(0.6)]),
                        startPoint: CGPoint(x: x, y: 0),
                        endPoint: CGPoint(x: x + yanak, y: 0)
                    )
                )
            }
        }
    }

    // MARK: - Katmanlar

    /// Arapça + Türkçe okunuş + meal, diğer ekranlardaki gibi **tek blok**
    /// hâlinde ve birlikte kayar (`ZikirMetni`). Sayı ve hedef bloğun altında
    /// sabit kalır: metin uzunken kayan kısım yalnızca metindir.
    private var metinKatmani: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 44)

            ZikirMetni(
                arapca: arapca,
                okunus: okunus,
                meal: anlam,
                arapcaGoster: depo.ayarlar.arapcaGoster,
                mealGoster: depo.ayarlar.anlamGoster,
                enFazlaYukseklik: 250,
                iriOkunus: true
            )
            // Çarkın üstünde okunacağı için metnin arkasına hafif bir koyuluk:
            // dişlerin dokusu yazının altında kalınca okunaklılık düşüyordu.
            .shadow(color: tema.zemin.opacity(0.85), radius: 10)
            .shadow(color: tema.zemin.opacity(0.55), radius: 22)
            .padding(.horizontal, 8)

            Spacer(minLength: 8)

            VStack(spacing: 2) {
                Text("\(sayi)")
                    .font(.system(size: 58, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(tema.metin)
                    .contentTransition(.numericText(value: Double(sayi)))
                    .animation(.snappy(duration: 0.12), value: sayi)
                    .shadow(color: tema.zemin.opacity(0.7), radius: 12)

                if let satir = devirSatiri {
                    Text(satir)
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                        .shadow(color: tema.zemin.opacity(0.7), radius: 8)
                }
            }

            Spacer(minLength: 52)
        }
    }

    /// Metin parmakla kaydırılamaz (bkz. `metinKatmani`), bu yüzden uzun
    /// sûrelerde tamamını okumak için ayrı bir sayfa gerekiyor. Eşik, bloğun
    /// 250 punto içine sığmayı bıraktığı yerin biraz altında.
    private var metinUzun: Bool {
        (depo.ayarlar.arapcaGoster ? arapca.count : 0)
            + okunus.count
            + (depo.ayarlar.anlamGoster ? anlam.count : 0) > 320
    }

    private var ustCubuk: some View {
        VStack {
            HStack {
                Button {
                    tasAyarAcik = true
                } label: {
                    Image(systemName: "scalemass")
                        .font(.system(size: 15))
                        .foregroundStyle(tema.ikincilMetin)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Taşın ağırlığı ve sesi")
                FonSesiDugmesi()
                Spacer()
                if metinUzun {
                    Button {
                        metinSayfasiAcik = true
                    } label: {
                        Image(systemName: "text.alignleft")
                            .font(.system(size: 15))
                            .foregroundStyle(tema.ikincilMetin)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Metnin tamamı")
                }
                if kaynak == .zikir {
                    Button {
                        zikirSeciciAcik = true
                    } label: {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 15))
                            .foregroundStyle(tema.ikincilMetin)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                }
            }
            Spacer()
        }
        .padding(.top, 6)
        .padding(.horizontal, 4)
    }

    /// Basılı tutarken dolan halka. Geri bildirim olmadan çıkış hareketi
    /// "çalışmıyor" gibi duruyordu; halka dolunca ekran kapanır.
    private var cikisHalkasi: some View {
        Circle()
            .trim(from: 0, to: basiliTutuluyor ? 1 : 0)
            .stroke(tema.vurgu.opacity(0.85), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .frame(width: 84, height: 84)
            .opacity(basiliTutuluyor ? 1 : 0)
            .animation(basiliTutuluyor
                       ? .linear(duration: Self.cikisSuresi)
                       : .easeOut(duration: 0.18), value: basiliTutuluyor)
    }

    private var ipucuKatmani: some View {
        VStack {
            Spacer()
            if ipucuGoster {
                Text("ağır ağır çevir · her diş bir zikir · çıkmak için basılı tut")
                    .font(.caption2)
                    .foregroundStyle(tema.ucuncuMetin)
                    .padding(.bottom, 28)
                    .transition(.opacity)
            }
        }
    }
}

/// Taş çarkın ağırlığı ve sesi. Köşedeki soluk düğmeden açılır; sayfa alçak
/// ve yarı saydam, arkadaki taş görünür kalır.
private struct TasAyarSayfasi: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    private static let sesler: [VurusSesi] = [.kayitTasKayma, .kayitTasKayma2, .kayitTas, .kayitTas2, .kapali]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Taş")
                    .font(.headline)
                    .foregroundStyle(tema.metin)
                Spacer()
                Button("Kapat") { kapat() }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Ağırlık")
                    .font(.subheadline)
                    .foregroundStyle(tema.ikincilMetin)
                HStack(spacing: 10) {
                    Image(systemName: "feather").foregroundStyle(tema.ucuncuMetin)
                    Slider(value: $depo.ayarlar.carkAgirligi, in: 0...1)
                        .tint(tema.vurgu)
                    Image(systemName: "scalemass.fill").foregroundStyle(tema.ucuncuMetin)
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Ses")
                    .font(.subheadline)
                    .foregroundStyle(tema.ikincilMetin)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Self.sesler) { ses in
                            let secili = depo.ayarlar.carkSesi == ses
                            Button {
                                depo.ayarlar.carkSesi = ses
                                if ses != .kapali {
                                    StokSesCalar.paylasilan.onizle(ses, sesSeviyesi: depo.ayarlar.sesSeviyesi)
                                }
                                Haptik.paylasilan.secim()
                            } label: {
                                Text(ses.baslik.replacingOccurrences(of: " (kayıt)", with: ""))
                                    .font(.footnote)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .foregroundStyle(secili ? tema.zemin : tema.metin)
                                    .background(secili ? tema.vurgu : tema.dolgu, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(20)
        .presentationDetents([.height(270)])
        .presentationBackground(.ultraThinMaterial)
    }
}

/// Çark ekranında metnin tamamı. Çarkın kendi ekranında blok parmakla
/// kaydırılamaz — her dokunuş çarka ait olmalı — bu yüzden uzun sûreler
/// burada, serbestçe kaydırılabilen bir sayfada okunur.
private struct CarkMetinSayfasi: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    let arapca: String
    let okunus: String
    let anlam: String

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if depo.ayarlar.arapcaGoster, !arapca.isEmpty {
                        ArapcaMetin(metin: arapca, boyut: 26)
                    }
                    if !okunus.isEmpty {
                        Text(okunus)
                            .font(.body)
                            .foregroundStyle(tema.metin)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if depo.ayarlar.anlamGoster, !anlam.isEmpty {
                        Text(anlam)
                            .font(.callout)
                            .foregroundStyle(tema.ikincilMetin)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(tema.zemin)
            .navigationTitle("Metin")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { kapat() }
                }
            }
        }
    }
}

#Preview {
    CarkGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}
