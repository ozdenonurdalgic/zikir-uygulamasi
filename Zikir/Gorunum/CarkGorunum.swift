import SwiftUI
import UIKit

// MARK: - Çark motoru

/// Serbest dönen çarkın fiziği.
///
/// Model, ağırlığı olan bir volan: parmak bırakınca hemen durmaz, sürtünmeyle
/// yavaşlar. İki ayrı sürtünme var, çünkü tek başına ikisi de yanlış hissettirir:
///
/// * **Viskoz** (`viskoz · ω`) hıza orantılıdır; hızlıyken çok, yavaşken az
///   frenler. Tek başına bırakılırsa çark matematiksel olarak hiç durmaz,
///   sonsuza kadar sürünür.
/// * **Kuru sürtünme** (`kuru · sign(ω)`) hızdan bağımsız sabit bir frendir;
///   çarkı gerçekten durduran budur. Tek başına bırakılırsa da hızlı dönüş
///   doğal olmayan biçimde, düz bir yavaşlamayla söner.
///
/// Yavaşlayınca **diş oturması** devreye girer: çark en yakın dişin ortasına bir
/// yay gibi çekilir ve orada durur. Gerçek bir çıtçıtlı çark iki dişin arasında
/// durmaz; bu olmadan çark rastgele bir açıda kalır ve oyuncak gibi hissettirir.
///
/// Parmak değdiği anda çark **kavranır**: hız bir anda kırılır. Kullanıcının
/// istediği davranış buydu — elin kazara değerse dönen çark yavaşlamalı.
@MainActor
final class CarkMotoru: ObservableObject {

    // MARK: Ayarlanabilir fizik

    /// Çevredeki diş sayısı. Bir tam tur = bu kadar zikir.
    static let disSayisi = 33
    static var adim: Double { 2 * .pi / Double(disSayisi) }

    /// Hıza orantılı sürtünme (1/sn).
    ///
    /// Bu iki katsayı savuruşun kaç zikir ekleyeceğini belirler. Sert bir
    /// savuruş (≈10 rad/sn) yaklaşık 13 diş, var gücüyle atılan bir savuruş
    /// 35-40 diş döndürür. Daha az isteniyorsa ikisini birden büyütmek yeter.
    static let viskoz: Double = 3.0
    /// Hızdan bağımsız kuru sürtünme (rad/sn²).
    static let kuru: Double = 3.5
    /// Bu hızın altında çark en yakın dişe oturmaya başlar (rad/sn).
    static let oturmaEsigi: Double = 1.0
    /// Oturma yayının sertliği ve sönümü.
    static let oturmaYayi: Double = 60
    static let oturmaSonumu: Double = 7
    /// Parmak değince hızın kaçta kaçı kalır (kavrama).
    static let kavramaOrani: Double = 0.18
    /// En yüksek hız — bir çırpıda çarkı fırlatıp saymayı kaçırmamak için.
    static let enYuksekHiz: Double = 20

    // MARK: Durum

    @Published private(set) var aci: Double = 0        // radyan
    @Published private(set) var hiz: Double = 0        // rad/sn
    @Published private(set) var parmakta = false

    /// Bir diş geçtiğinde çağrılır: `+1` ileri, `-1` geri.
    /// Sayım burada değil, ekranda yapılır; motor yalnızca dişi haber verir.
    var disGecti: ((Int) -> Void)?

    /// Serbest dönüş açık mı — kapalıyken çark yalnızca hareket ettiği sürece
    /// sayar, salınıp kendi kendine saymaz.
    var serbestDonus = true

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

    /// Parmak değdi: dönen çark kavranır.
    func kavra() {
        parmakta = true
        hiz *= Self.kavramaOrani
        if abs(hiz) < 0.35 { hiz = 0 }
    }

    /// Parmak sürüklendi. `deltaAci` radyan cinsinden, ileri yönü pozitif.
    func surukle(_ deltaAci: Double) {
        aci += deltaAci
        disleriIsle()
    }

    /// Parmak kalktı; çark bu hızla serbest kalır.
    ///
    /// Serbest dönüş kapalıysa momentum verilmez: çark parmakla nereye
    /// getirildiyse orada, en yakın dişe oturarak kalır.
    func birak(hiz yeni: Double) {
        parmakta = false
        guard serbestDonus else { hiz = 0; return }
        hiz = min(max(yeni, -Self.enYuksekHiz), Self.enYuksekHiz)
    }

    /// Çarkı olduğu yerde durdurur (ekrandan çıkarken).
    func sifirla() {
        hiz = 0
        parmakta = false
    }

    // MARK: Adım

    private func ilerle() {
        let simdi = Date()
        let dt = min(simdi.timeIntervalSince(sonAn), 1.0 / 20.0)   // takılmada sıçramasın
        sonAn = simdi
        guard dt > 0 else { return }
        guard !parmakta else { return }        // parmaktayken açıyı parmak sürüyor

        // Sürtünmeler
        hiz -= Self.viskoz * hiz * dt
        let kuruAzalma = Self.kuru * dt
        if abs(hiz) <= kuruAzalma {
            hiz = 0
        } else {
            hiz -= kuruAzalma * (hiz > 0 ? 1 : -1)
        }

        // Diş oturması: yavaşlayınca en yakın dişin ortasına çekilir. Serbest
        // dönüş kapalıyken de çalışır — çark iki dişin arasında kalmasın.
        if abs(hiz) < Self.oturmaEsigi {
            let enYakin = (aci / Self.adim).rounded() * Self.adim
            let fark = enYakin - aci
            hiz += (Self.oturmaYayi * fark - Self.oturmaSonumu * hiz) * dt
            if abs(fark) < 0.0006, abs(hiz) < 0.05 {
                aci = enYakin
                hiz = 0
            }
        }

        guard hiz != 0 else { return }
        aci += hiz * dt
        disleriIsle()
    }

    /// Geçilen her dişi tek tek haber verir. Hızlı dönüşte birden çok diş bir
    /// karede geçebilir; döngü hepsini sayar, hiçbiri atlanmaz — sayının
    /// doğruluğu titreşimin akıcılığından önce gelir.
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

// MARK: - Çark ekranı

/// Çark zen modu: üstten bakılan bir dişli. Yukarı savurmak çarkı ileri
/// döndürüp zikri artırır, aşağı savurmak durdurup geri çevirir.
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

    private static let cikisSuresi: Double = 0.9
    /// Ekrandaki sürüklemeyi açıya çeviren yarıçap (punto). Küçültmek çarkı
    /// daha hassas, büyütmek daha ağır hissettirir.
    private static let surukleYaricapi: Double = 150

    @State private var sonNokta: CGFloat?
    @State private var basmaBaslangici: Date?
    @State private var cikiliyor = false
    @State private var ipucuGoster = true
    @State private var zikirSeciciAcik = false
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

    var body: some View {
        ZStack {
            tema.zemin.ignoresSafeArea()

            carkKatmani
                .contentShape(Rectangle())
                .gesture(hareket)
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: Self.cikisSuresi, maximumDistance: 40)
                        .onEnded { _ in cik() }
                )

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
            cark.serbestDonus = depo.ayarlar.carkSerbestDonus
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
            // Arka plandayken çark dönmeye devam edip sessizce saymasın.
            if yeni != .active { cark.sifirla() }
        }
        .onChange(of: depo.ayarlar.carkSerbestDonus) { _, yeni in
            cark.serbestDonus = yeni
        }
        .task {
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            withAnimation(.easeOut(duration: 0.8)) { ipucuGoster = false }
        }
    }

    // MARK: - Sayım

    /// Bir diş geçti. Sayım burada yapılır; titreşim ve ses hız arttıkça
    /// seyrekleşir ama **sayı hiçbir zaman atlanmaz**.
    private func disGecti(_ yon: Int) {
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

    /// Titreşim ve ses. Çark hızlıyken saniyede onlarca diş geçer; hepsine
    /// tam güç titreşim vermek hem motoru boğar hem de elde matkap hissi
    /// yaratır. Hızlandıkça aralık açılır ve vuruş hafifler — gerçek bir
    /// çıtçıtın hızlanınca uğultuya dönüşmesi gibi.
    private func geriBildirim(sonuc: VurusSonucu?, ileri: Bool) {
        let simdi = Date()
        let hizli = abs(cark.hiz) > 6

        if simdi.timeIntervalSince(sonTitresim) > (hizli ? 0.032 : 0.012) {
            sonTitresim = simdi
            if let sonuc, sonuc != .normal, !hizli {
                switch sonuc {
                case .doruk: Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
                case .hedef: Haptik.paylasilan.hedefTamamlandi()
                case .normal: break
                }
            } else if ileri {
                Haptik.paylasilan.vurus(hizli ? .cokHafif : depo.ayarlar.vurusTitresimi)
            } else {
                Haptik.paylasilan.geriVurus(hizli ? .cokHafif : depo.ayarlar.vurusTitresimi)
            }
        }

        if simdi.timeIntervalSince(sonSes) > (hizli ? 0.055 : 0.02) {
            sonSes = simdi
            StokSesCalar.vurusCal(depo.ayarlar)
        }
    }

    // MARK: - Hareket

    private var hareket: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { deger in
                if sonNokta == nil {
                    // İlk temas: dönen çark kavranır.
                    cark.kavra()
                    sonNokta = deger.translation.height
                    return
                }
                let fark = deger.translation.height - (sonNokta ?? 0)
                sonNokta = deger.translation.height
                // Ekranda yukarı = negatif; çarkın ileri yönü pozitif olsun.
                cark.surukle(-Double(fark) / Self.surukleYaricapi)
            }
            .onEnded { deger in
                sonNokta = nil
                let hiz = -Double(deger.velocity.height) / Self.surukleYaricapi
                cark.birak(hiz: hiz)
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
        GeometryReader { olcu in
            Canvas { ctx, boyut in
                let merkez = CGPoint(x: boyut.width / 2, y: boyut.height / 2)
                let R = min(boyut.width, boyut.height) * 0.36

                // Hızlıyken arkada iki soluk kopya: gözün hareket bulanıklığı.
                let bulanik = min(abs(cark.hiz) / 14, 1)
                if bulanik > 0.05 {
                    for (gecikme, saydam) in [(0.020, 0.22), (0.040, 0.10)] {
                        cizCark(ctx, merkez: merkez, R: R,
                                aci: cark.aci - cark.hiz * gecikme,
                                saydamlik: saydam * bulanik, sade: true)
                    }
                }
                cizCark(ctx, merkez: merkez, R: R, aci: cark.aci, saydamlik: 1, sade: false)
            }
            .frame(width: olcu.size.width, height: olcu.size.height)
        }
        .ignoresSafeArea()
    }

    /// Üstten görünen dişli: dış dişler, gövde, göbek, kollar ve bir işaret.
    private func cizCark(_ ctx: GraphicsContext, merkez: CGPoint, R: CGFloat,
                         aci: Double, saydamlik: Double, sade: Bool) {
        var k = ctx
        k.translateBy(x: merkez.x, y: merkez.y)
        k.rotate(by: .radians(aci))
        k.opacity = saydamlik

        let disN = CarkMotoru.disSayisi
        let disYuksekligi = R * 0.12
        let govdeR = R - disYuksekligi

        // Dişler
        var disler = Path()
        for i in 0..<disN {
            let orta = Double(i) / Double(disN) * 2 * .pi
            let yariAcik = (.pi / Double(disN)) * 0.42    // dişin dip yarı genişliği
            let yariUc = yariAcik * 0.55                  // ucu daralır
            let noktalar = [
                (govdeR, orta - yariAcik), (R, orta - yariUc),
                (R, orta + yariUc), (govdeR, orta + yariAcik)
            ]
            for (indeks, (yari, a)) in noktalar.enumerated() {
                let p = CGPoint(x: yari * CGFloat(cos(a)), y: yari * CGFloat(sin(a)))
                if indeks == 0 { disler.move(to: p) } else { disler.addLine(to: p) }
            }
            disler.closeSubpath()
        }
        k.fill(disler, with: .color(tema.vurgu.opacity(0.85)))

        // Gövde
        let govde = Path(ellipseIn: CGRect(x: -govdeR, y: -govdeR,
                                           width: govdeR * 2, height: govdeR * 2))
        k.fill(govde, with: .color(tema.dolgu))
        k.stroke(govde, with: .color(tema.vurgu.opacity(0.55)), lineWidth: 2)

        if !sade {
            // Kollar: gövdeyi boşaltan altı yuvarlak pencere
            let kolSayisi = 6
            let pencereR = govdeR * 0.20
            let pencereMerkez = govdeR * 0.60
            for i in 0..<kolSayisi {
                let a = Double(i) / Double(kolSayisi) * 2 * .pi + .pi / Double(kolSayisi)
                let c = CGPoint(x: pencereMerkez * CGFloat(cos(a)),
                                y: pencereMerkez * CGFloat(sin(a)))
                let p = Path(ellipseIn: CGRect(x: c.x - pencereR, y: c.y - pencereR,
                                               width: pencereR * 2, height: pencereR * 2))
                k.fill(p, with: .color(tema.zemin))
                k.stroke(p, with: .color(tema.vurgu.opacity(0.25)), lineWidth: 1)
            }

            // Göbek
            let gobekR = govdeR * 0.24
            let gobek = Path(ellipseIn: CGRect(x: -gobekR, y: -gobekR,
                                               width: gobekR * 2, height: gobekR * 2))
            k.fill(gobek, with: .color(tema.zemin))
            k.stroke(gobek, with: .color(tema.vurgu.opacity(0.5)), lineWidth: 1.5)

            // Dönüşün görülebilmesi için tek bir işaret dişi
            let isaretR = R * 0.055
            let isaret = Path(ellipseIn: CGRect(x: govdeR * 0.86 - isaretR, y: -isaretR,
                                                width: isaretR * 2, height: isaretR * 2))
            k.fill(isaret, with: .color(tema.vurgu))
        }
    }

    // MARK: - Katmanlar

    private var metinKatmani: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 10)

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
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(tema.metin)
                    .contentTransition(.numericText(value: Double(sayi)))
                    .animation(.snappy(duration: 0.12), value: sayi)

                if hedef > 0 {
                    Text("hedef \(hedef)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.ucuncuMetin)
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
                            .foregroundStyle(tema.ucuncuMetin)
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

    private var cikisHalkasi: some View {
        Group {
            if cikiliyor {
                Circle()
                    .stroke(tema.vurgu.opacity(0.4), lineWidth: 3)
                    .frame(width: 70, height: 70)
            }
        }
    }

    private var ipucuKatmani: some View {
        VStack {
            Spacer()
            if ipucuGoster {
                Text("yukarı savur ileri · aşağı savur geri · çıkmak için basılı tut")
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
