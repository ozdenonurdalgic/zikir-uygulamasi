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
    /// Bu ikisi savuruşun çarkı ne kadar döndüreceğini belirler: hafif savuruş
    /// ≈8 diş, sert ≈38, var gücüyle ≈83 diş döndürür ve çark üç saniyeye
    /// yakın döner. Daha da uzun sürsün isteniyorsa ikisini birden küçültmek,
    /// daha çabuk dursun isteniyorsa büyütmek yeter.
    static let viskoz: Double = 1.1
    static let kuru: Double = 0.9

    /// Diş kuyusunun derinliği.
    ///
    /// Çıtçıtın yayı **her zaman** iter; çark hızlıyken tümsekleri atalet
    /// sayesinde aşar, yavaşlayınca bir kuyuya düşüp kalır. Eskiden bunun
    /// yerine "hız şu değerin altına inince yay devreye girsin" gibi bir eşik
    /// vardı; çark eşiği geçtiği anda ele geçirildiği için duruş yapay
    /// hissettiriyordu. Tork `-derinlik · sin(N·açı)` — kuyu dipleri tam diş
    /// ortalarına denk gelir ve kaçış hızı `2·√(derinlik/N)` ≈ 1,2 rad/sn olur.
    static let kuyuDerinligi: Double = 12
    /// Kuyuya düşerken devreye giren ek sönüm (gres). Bu olmadan çark kuyuda
    /// saniyelerce salınır; gerçek bir çıtçıt bir iki salınımda oturur.
    static let oturmaSonumu: Double = 9
    /// Ek sönümün hissedilmeye başladığı hız.
    static let oturmaEsigi: Double = 3.0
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

        // Kuyuya yaklaşırken gres: hız düştükçe sönüm artar. Sert bir eşik
        // yerine yumuşak bir rampa — geçiş fark edilmesin.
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

    private var okunus: String {
        guard kaynak == .vird else { return zikir.gosterilecekOkunus }
        return adim?.okunus ?? ""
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

            // 1) Gövde: tema renginden türeyen metalik geçiş. Ton tamamen
            //    temadan gelir — vurgu rengi metalin rengi, zemin ise kenarın
            //    karanlığıdır; böylece çark her temada oraya ait durur.
            ctx.fill(
                Path(govde),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: tema.zemin, location: 0.00),
                        .init(color: tema.dolgu.opacity(0.55), location: 0.10),
                        .init(color: tema.dolgu, location: 0.24),
                        .init(color: tema.kart, location: 0.38),
                        .init(color: tema.kart, location: 0.52),
                        .init(color: tema.dolgu, location: 0.70),
                        .init(color: tema.dolgu.opacity(0.55), location: 0.88),
                        .init(color: tema.zemin, location: 1.00),
                    ]),
                    startPoint: CGPoint(x: 0, y: govde.minY),
                    endPoint: CGPoint(x: 0, y: govde.maxY)
                )
            )

            // 2) Metalin rengi: vurgu renginden ince bir cila. Düz gri bir
            //    silindir temadan kopuk duruyordu.
            ctx.fill(
                Path(govde),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: tema.vurgu.opacity(0.00), location: 0.00),
                        .init(color: tema.vurgu.opacity(0.16), location: 0.34),
                        .init(color: tema.vurgu.opacity(0.10), location: 0.60),
                        .init(color: tema.vurgu.opacity(0.00), location: 1.00),
                    ]),
                    startPoint: CGPoint(x: 0, y: govde.minY),
                    endPoint: CGPoint(x: 0, y: govde.maxY)
                )
            )

            // 3) Parlama şeridi: dar, yumuşak bir ak bant. Silindiri yuvarlak
            //    gösteren asıl ayrıntı budur.
            let seritYuksekligi = R * 0.85
            let serit = CGRect(x: 0, y: parlakY - seritYuksekligi / 2,
                               width: W, height: seritYuksekligi)
            ctx.fill(
                Path(serit),
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: .white.opacity(0.00), location: 0.0),
                        .init(color: .white.opacity(0.13), location: 0.5),
                        .init(color: .white.opacity(0.00), location: 1.0),
                    ]),
                    startPoint: CGPoint(x: 0, y: serit.minY),
                    endPoint: CGPoint(x: 0, y: serit.maxY)
                )
            )

            // 4) Dişler. Fotoğraftaki gibi: aralarındaki boşluk neredeyse
            //    siyah, diş yüzeyi ise ışığı tutan kalın bir blok. Önce bütün
            //    silindir karartılır (diş araları), sonra diş yüzeyleri
            //    üstüne aydınlık olarak çizilir.
            ctx.fill(Path(govde), with: .color(tema.zemin.opacity(0.62)))

            // Çark hızlandıkça kontrast söner: dönen tekerlek bulanıklaşır.
            let bulanik = min(abs(cark.hiz) / 18, 1)
            let netlik = 1 - 0.55 * bulanik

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

                // Parlama şeridine yakın diş daha aydınlık.
                let uzaklik = abs((y1 + y2) / 2 - parlakY) / max(R, 1)
                let parlama = exp(-Double(uzaklik * uzaklik) * 6)
                let aydinlik = (0.30 + 0.55 * parlama) * egim * netlik

                // Diş yüzeyi: üstü aydınlık (ışığa dönük), altı gölgeli. Tek
                // renk olsaydı düz bir şerit gibi dururdu; dişe hacmini veren
                // bu kendi içindeki geçiş.
                let yuz = CGRect(x: 0, y: y1, width: W, height: yukseklik)
                ctx.fill(
                    Path(yuz),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: tema.metin.opacity(aydinlik * 0.30), location: 0.00),
                            .init(color: tema.metin.opacity(aydinlik * 0.16), location: 0.45),
                            .init(color: tema.zemin.opacity(0.22 * egim), location: 1.00),
                        ]),
                        startPoint: CGPoint(x: 0, y: yuz.minY),
                        endPoint: CGPoint(x: 0, y: yuz.maxY)
                    )
                )

                // Üst pah: dişin kenarındaki ince keskin ışık. Fotoğrafta
                // dişleri birbirinden ayıran en belirgin ayrıntı bu.
                let pah = max(0.6, min(2.2, yukseklik * 0.16))
                ctx.fill(
                    Path(CGRect(x: 0, y: y1, width: W, height: pah)),
                    with: .color(.white.opacity((0.10 + 0.30 * parlama) * egim * netlik))
                )

                // Dişin dibindeki gölge: boşluğa düşen karanlık.
                ctx.fill(
                    Path(CGRect(x: 0, y: y2 - pah * 0.7, width: W, height: pah * 0.7)),
                    with: .color(tema.zemin.opacity(0.45 * egim))
                )

                // Yıpranma izleri: yüzeydeki çizikler. Kaynakları dişin
                // kendi indeksinden türetildiği için çarkla birlikte dönerler,
                // ekranda sabit durmazlar.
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
                            with: .color(.white.opacity(0.05 * egim * netlik))
                        )
                    }
                }
            }

            // 5) Kenarlar: silindirin ufka kaçtığı yer iyice kararsın.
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

            // 6) Tekerleğin yan yanakları: en solda ve en sağda koyu şerit.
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

    private var metinKatmani: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)

            if !okunus.isEmpty {
                Text(okunus)
                    .font(.callout)
                    .foregroundStyle(tema.ikincilMetin)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.horizontal, 40)
            }

            Spacer()

            VStack(spacing: 2) {
                Text("\(sayi)")
                    .font(.system(size: 64, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(tema.metin)
                    .contentTransition(.numericText(value: Double(sayi)))
                    .animation(.snappy(duration: 0.12), value: sayi)
                    .shadow(color: tema.zemin.opacity(0.7), radius: 12)

                if hedef > 0 {
                    Text("hedef \(hedef)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }
            }

            Spacer()
            Spacer(minLength: 40)
        }
    }

    private var ustCubuk: some View {
        VStack {
            HStack {
                Spacer()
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

#Preview {
    CarkGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}
