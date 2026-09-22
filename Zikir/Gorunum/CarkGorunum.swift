import SwiftUI
import UIKit

// MARK: - Çark motoru

/// Serbest dönen çarkın fiziği.
///
/// Model, ağırlığı olan bir volan: parmak bırakınca hemen durmaz, sürtünmeyle
/// yavaşlar. İki ayrı sürtünme var, çünkü tek başına ikisi de yanlış hissettirir:
///
/// * **Viskoz** (`viskoz · ω`) hıza orantılıdır; hızlıyken çok, yavaşken az
///   frenler. Tek başına bırakılırsa çark matematiksel olarak hiç durmaz.
/// * **Kuru sürtünme** (`kuru · sign(ω)`) hızdan bağımsız sabit bir frendir;
///   çarkı gerçekten durduran budur. Tek başına ise yavaşlama düz ve cansız olur.
///
/// Yavaşlayınca **diş oturması** devreye girer: çark en yakın dişin ortasına bir
/// yay gibi çekilir ve orada durur. Gerçek bir çıtçıtlı çark iki dişin arasında
/// durmaz; bu olmadan çark rastgele bir açıda kalır.
///
/// Parmak değdiği anda çark **kavranır**: hız bir anda kırılır — dönen bir
/// çarkı avuçla tutmak gibi.
@MainActor
final class CarkMotoru: ObservableObject {

    /// Çevredeki diş (kaburga) sayısı.
    static let disSayisi = 33
    static var adim: Double { 2 * .pi / Double(disSayisi) }

    /// Hıza orantılı sürtünme (1/sn) ve hızdan bağımsız kuru sürtünme (rad/sn²).
    ///
    /// Bu ikisi savuruşun çarkı ne kadar döndüreceğini belirler. Daha uzun
    /// dönsün isteniyorsa ikisini birden küçültmek, daha çabuk dursun
    /// isteniyorsa büyütmek yeter.
    ///
    /// Bu değerlerle: hafif savuruş 1,9 sn / 16 diş, orta 3,3 sn / 57 diş,
    /// sert 4,1 sn / 101 diş, var gücüyle 4,2 sn / 122 diş. Rakamlar
    /// `arac/cark_olc.py` ile bu modelin kendisinden ölçüldü — betik
    /// `ilerle()` ile birebir aynı ayrık adımı çalıştırır, tahmin değildir.
    static let viskoz: Double = 0.7
    static let kuru: Double = 0.5

    /// Diş kuyusunun derinliği.
    ///
    /// Çıtçıtın yayı **her zaman** iter; çark hızlıyken tümsekleri atalet
    /// sayesinde aşar, yavaşlayınca bir kuyuya düşüp kalır. Tork
    /// `-derinlik · sin(N·açı)` — kuyu dipleri tam diş ortalarına denk gelir
    /// ve çarkın kuyuya yakalandığı hız `2·√(derinlik/N)` olur.
    static let kuyuDerinligi: Double = 9

    /// Kuyuya düştükten **sonra** devreye giren sönüm (gres) ve hissedilmeye
    /// başladığı hız — eşik yakalanma hızının (≈1,04 rad/sn) hemen üstünde ki
    /// gres yalnızca kuyudaki salınımı bastırsın, serbest dönüşe karışmasın.
    static let oturmaSonumu: Double = 20
    static let oturmaEsigi: Double = 1.25

    /// Parmak değince hızın kaçta kaçı kalır.
    static let kavramaOrani: Double = 0.18
    static let enYuksekHiz: Double = 20

    @Published private(set) var aci: Double = 0        // radyan
    @Published private(set) var hiz: Double = 0        // rad/sn
    @Published private(set) var parmakta = false

    /// Bir diş geçtiğinde çağrılır: `+1` ileri, `-1` geri.
    var disGecti: ((Int) -> Void)?

    private var kaynak: DispatchSourceTimer?
    private var sonAn = Date()
    private var sonDis = 0

    // MARK: Yaşam döngüsü

    func baslat() {
        durdur()
        sonAn = Date()
        sonDis = Int(floor(aci / Self.adim))
        let yeni = DispatchSource.makeTimerSource(queue: .main)
        // 90 Hz: ekran 60 ya da 120 Hz olsun, fizik ikisinde de akıcı kalsın.
        yeni.schedule(deadline: .now(), repeating: 1.0 / 90.0, leeway: .milliseconds(1))
        yeni.setEventHandler { [weak self] in
            Task { @MainActor in self?.ilerle() }
        }
        kaynak = yeni
        yeni.resume()
    }

    func durdur() {
        kaynak?.cancel()
        kaynak = nil
    }

    // MARK: Parmak

    func kavra() {
        parmakta = true
        hiz *= Self.kavramaOrani
        if abs(hiz) < 0.35 { hiz = 0 }
    }

    /// Parmak sürüklendi. `deltaAci` radyan, ileri yönü pozitif.
    func surukle(_ deltaAci: Double) {
        aci += deltaAci
        disleriIsle()
    }

    /// Parmak kalktı; çark bu hızla serbest kalır.
    func birak(hiz yeni: Double) {
        parmakta = false
        hiz = min(max(yeni, -Self.enYuksekHiz), Self.enYuksekHiz)
    }

    func sifirla() {
        hiz = 0
        parmakta = false
    }

    // MARK: Adım

    private func ilerle() {
        let simdi = Date()
        let dt = min(simdi.timeIntervalSince(sonAn), 1.0 / 20.0)
        sonAn = simdi
        guard dt > 0, !parmakta else { return }

        hiz -= Self.viskoz * hiz * dt
        let kuruAzalma = Self.kuru * dt
        if abs(hiz) <= kuruAzalma {
            hiz = 0
        } else {
            hiz -= kuruAzalma * (hiz > 0 ? 1 : -1)
        }

        // Diş kuyusu: her zaman iter. Hızlıyken tümsek aşılır (ortalama etkisi
        // sıfırdır, yalnızca dişten dişe hafif bir nabız verir), yavaşlayınca
        // çark bir kuyuya düşer.
        hiz -= Self.kuyuDerinligi * sin(Double(Self.disSayisi) * aci) * dt

        // Gres: yalnızca çark kuyuya yakalandıktan sonra. Eşik, yakalanma
        // hızının hemen üstünde olduğu için serbest dönüşe karışmaz; burada
        // yaptığı tek iş kuyudaki salınımı bir iki sallanışta oturtmak.
        // Rampa (oran) sayesinde devreye girişi de sıfırdan başlar.
        if abs(hiz) < Self.oturmaEsigi {
            let oran = 1 - abs(hiz) / Self.oturmaEsigi
            hiz -= Self.oturmaSonumu * oran * hiz * dt
        }

        guard hiz != 0 else { return }
        aci += hiz * dt
        disleriIsle()
    }

    /// Geçilen her dişi tek tek haber verir. Hızlı dönüşte bir karede birden
    /// çok diş geçebilir; döngü hepsini sayar, hiçbiri atlanmaz.
    private func disleriIsle() {
        let yeniDis = Int(floor(aci / Self.adim))
        guard yeniDis != sonDis else { return }
        let yon = yeniDis > sonDis ? 1 : -1
        while sonDis != yeniDis {
            sonDis += yon
            disGecti?(yon)
        }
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
    @State private var hamleSayildi = false
    @State private var suruklemeTabani: CGFloat = 0
    @State private var sonTitresim = Date.distantPast
    @State private var sonSes = Date.distantPast

    private var zikir: Zikir { depo.seciliZikir }
    private var adim: VirdAdimi? { depo.virdAdimi }

    private var sayi: Int {
        kaynak == .vird ? depo.virdDurumu.adimSayaci : depo.sayac(zikir.id)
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

    /// Çarkın her dişi mi sayılsın, yoksa her hamle bir mi? Sayaç ve zen
    /// ekranlarıyla aynı ayar; ayrı bir anahtar eklenmedi.
    private var herDisSayar: Bool { depo.ayarlar.suruklemeCoklu }

    var body: some View {
        ZStack {
            carkKatmani.ignoresSafeArea()

            BasincliAlan(
                basti: { _ in cark.kavra(); hamleSayildi = false; suruklemeTabani = 0 },
                hareket: { fark, toplam, basinc in surukleHareket(fark, toplam, basinc) },
                birakti: { hiz, basinc in birak(hiz, basinc) },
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
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .sheet(isPresented: $zikirSeciciAcik) {
            ZikirSeciciGorunum { secilen in
                depo.seciliZikirID = secilen.id
                Haptik.paylasilan.secim()
            }
        }
        .sheet(isPresented: $metinSayfasiAcik) {
            CarkMetinSayfasi(arapca: arapca, okunus: okunus, anlam: anlam)
                .environmentObject(depo)
                .environment(\.tema, depo.ayarlar.tema)
        }
        .onAppear {
            if kaynak == .vird { depo.virdiHazirla() }
            Haptik.paylasilan.hazirla()
            StokSesCalar.gerekirseHazirla(depo.ayarlar)
            cark.disGecti = { yon in disGecti(yon) }
            cark.baslat()
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            cark.durdur()
            UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
            depo.kaydetHemen()
        }
        .onChange(of: asama) { _, yeni in
            if yeni != .active { cark.sifirla() }
        }
        .task {
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            withAnimation(.easeOut(duration: 0.8)) { ipucuGoster = false }
        }
    }

    // MARK: - Hareket

    /// Parmak ekranda: çark parmağı birebir takip eder. Sayım ayara bağlı —
    /// her diş ya da hamle başına bir.
    private func surukleHareket(_ fark: CGFloat, _ toplam: CGFloat, _ basinc: CGFloat) {
        cark.surukle(-Double(fark) / Self.surukleYaricapi)

        guard !herDisSayar else { return }      // sayımı dişler yapıyor
        guard !hamleSayildi else { return }
        let esik = max(12, depo.ayarlar.suruklemeEsigi)
        if toplam <= -esik {
            hamleSayildi = true
            say(+1)
        } else if toplam >= esik {
            hamleSayildi = true
            say(-1)
        }
    }

    /// Parmak kalktı. Hızı savuruşun hızı **ve gücü** birlikte belirler:
    /// aynı hızda ama daha bastırarak atılan savuruş çarkı daha çok döndürür.
    private func birak(_ hizPt: CGFloat, _ basinc: CGFloat) {
        let temel = -Double(hizPt) / Self.surukleYaricapi
        let guc = 0.65 + 0.85 * Double(basinc)
        cark.birak(hiz: temel * guc)
        hamleSayildi = false
        suruklemeTabani = 0
    }

    // MARK: - Sayım

    /// Çarkın dişi geçti. Diş her zaman **hisset**tirilir (çarkın dokusu budur)
    /// ama sayıya ancak "her hamlede çoklu sayım" açıkken işlenir.
    private func disGecti(_ yon: Int) {
        if herDisSayar {
            say(yon)
        } else {
            disTitresimi()
        }
    }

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

    /// Çarkın dişine basılan titreşimin şiddeti.
    ///
    /// Yavaşken **en üst kademe**: tek tek geçen dişler avuçta ağır ağır
    /// hissedilsin. Hızlandıkça kademe düşer — hem gerçekçi olduğu için (bir
    /// çıtçıt hızlanınca ayrı ayrı darbeler uğultuya dönüşür), hem de saniyede
    /// onlarca tam güç darbe motoru boğup elde matkap hissi yarattığı için.
    ///
    /// Titreşim ayarı kapalıysa hiç çalınmaz; onun dışında kademeyi çarkın
    /// hızı belirler, kullanıcının seçtiği şiddet değil — burada aranan şey
    /// çarkın ağırlığını hissettirmek.
    private func disSiddeti() -> TitresimSiddeti {
        guard depo.ayarlar.vurusTitresimi != .kapali else { return .kapali }
        switch abs(cark.hiz) {
        case ..<1.5:  return .sarsici
        case ..<3.0:  return .agir
        case ..<5.5:  return .guclu
        case ..<9.0:  return .orta
        case ..<14.0: return .hafif
        default:      return .cokHafif
        }
    }

    /// Titreşimin en sık ne kadar çalınabileceği. Yavaşken sınır neredeyse yok
    /// (dişler zaten seyrek geçer), hızlandıkça açılır.
    private func titresimAraligi() -> TimeInterval {
        switch abs(cark.hiz) {
        case ..<3.0:  return 0.010
        case ..<7.0:  return 0.022
        case ..<12.0: return 0.038
        default:      return 0.055
        }
    }

    /// Sayılmayan dişin tıkı. Şiddeti sayılan vuruşla aynı eğriden gelir;
    /// tek farkı doruk/hedef desenlerinin çalınmaması.
    private func disTitresimi() {
        let siddet = disSiddeti()
        guard siddet != .kapali else { return }
        let simdi = Date()
        guard simdi.timeIntervalSince(sonTitresim) > titresimAraligi() else { return }
        sonTitresim = simdi
        Haptik.paylasilan.vurus(siddet)
    }

    /// Sayılan vuruşun geri bildirimi. Şiddet yine çarkın hızından gelir;
    /// doruk ve hedef desenleri yalnızca çark yavaşken çalınır, çünkü hızlı
    /// dönerken uzun bir desen bir sonraki dişe yetişemez.
    private func geriBildirim(sonuc: VurusSonucu?, ileri: Bool) {
        let simdi = Date()
        let hizli = abs(cark.hiz) > 6
        let siddet = disSiddeti()

        if siddet != .kapali, simdi.timeIntervalSince(sonTitresim) > titresimAraligi() {
            sonTitresim = simdi
            if let sonuc, sonuc != .normal, !hizli {
                switch sonuc {
                case .doruk: Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
                case .hedef: Haptik.paylasilan.hedefTamamlandi()
                case .normal: break
                }
            } else if ileri {
                Haptik.paylasilan.vurus(siddet)
            } else {
                Haptik.paylasilan.geriVurus(siddet)
            }
        }

        if simdi.timeIntervalSince(sonSes) > (hizli ? 0.055 : 0.02) {
            sonSes = simdi
            StokSesCalar.vurusCal(depo.ayarlar)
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
            // Dişin kapladığı pay: kalanı boşluktur. Gerçek bir dişlide diş
            // ile boşluk kabaca yarı yarıyadır, diş biraz daha geniş görünür.
            let disPayi = 0.56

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

                if hedef > 0 {
                    Text("hedef \(hedef)")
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
                Text("savur ve bırak · bastırdıkça hızlanır · çıkmak için basılı tut")
                    .font(.caption2)
                    .foregroundStyle(tema.ucuncuMetin)
                    .padding(.bottom, 28)
                    .transition(.opacity)
            }
        }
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
