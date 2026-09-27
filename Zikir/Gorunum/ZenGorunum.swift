import SwiftUI
import Foundation
import UIKit

/// Zen ekranının neyi saydığı.
enum ZenKaynagi {
    /// Seçili zikir, kendi hedefiyle.
    case zikir
    /// Aktif virdin bulunulan adımı; adım dolunca kendiliğinden bir sonrakine geçer.
    case vird
}

/// Zikir ve vird ekranlarının sade hâli.
///
/// Ekranda yalnızca Arapça metin, okunuş ve kaçıncı çekildiği durur (meal
/// yok; zikrin kendisine odaklanılsın diye). İçselleştirme önerisi arada bir
/// belirip kaybolur;
/// başlık çubuğu, sekmeler, düğmeler yoktur. Dokunulan yerden su halkaları
/// yayılır, kenara çarpınca geri döner ve sönene kadar devam eder. Çıkmak
/// için ekrana basılı tutulur.
///
/// **Sayma yöntemi dalganın biçimini de belirler.** Dokunma modunda her
/// dokunuş her yöne aynı açılan tek bir halka üretir. Sürükleme modunda parmak
/// ardında iz halkaları bırakır: her biri bırakıldığı noktadan büyümeye
/// başladığı için, parmak dalgadan hızlı gittiğinde halkaların ortak zarfı
/// denizden geçen bir teknenin V izini çizer. (Gerçek Kelvin izi de böyle
/// oluşur.)
struct ZenGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var dalgalar = DalgaMotoru()

    let kaynak: ZenKaynagi

    init(kaynak: ZenKaynagi = .zikir) {
        self.kaynak = kaynak
    }

    private static let cikisSuresi: Double = 0.9

    @State private var haptikGorevi: Task<Void, Never>?
    @State private var basmaBaslangici: Date?
    @State private var basmaNoktasi: CGPoint = .zero
    @State private var sonIzNoktasi: CGPoint?
    @State private var suruklemeTabani: CGFloat = 0
    @State private var flickSayildi = false
    @State private var cikiliyor = false
    @State private var ipucuGoster = true
    @State private var arkaSesAcik = false
    @State private var zikirSeciciAcik = false
    @State private var icsellestirmeAcik = false
    @State private var dalgaAyarAcik = false

    // MARK: - İçerik kaynağı

    private var zikir: Zikir { depo.seciliZikir }
    private var adim: VirdAdimi? { depo.virdAdimi }

    private var arapca: String {
        kaynak == .vird ? (adim?.arapca ?? "") : zikir.arapca
    }

    /// Vird adımının bağlı olduğu zikir: sûre adımlarında tam okunuş ve meal
    /// oradan gelir, adımın kendi metni kısa addır.
    private var adimZikri: Zikir? { adim?.zikirID.flatMap { depo.zikir($0) } }

    private var okunus: String {
        guard kaynak == .vird else { return zikir.gosterilecekOkunus }
        if let tam = adimZikri?.okunusTam, !tam.isEmpty { return tam }
        return adim?.okunus ?? ""
    }

    private var sayi: Int {
        kaynak == .vird ? depo.virdDurumu.adimSayaci : depo.sayac(zikir.id)
    }

    private var hedef: Int {
        kaynak == .vird ? (adim?.adet ?? 0) : zikir.hedef
    }

    private var virdBitti: Bool { kaynak == .vird && depo.virdDurumu.tamamlandi }

    /// Bu zikri çekerken zihinde neye odaklanılabileceğine dair kısa öneri.
    /// Boşsa üst çubukta düğme çıkmaz.
    private var icsellestirme: String {
        kaynak == .vird ? (adimZikri?.icsellestirme ?? "") : zikir.icsellestirme
    }

    var body: some View {
        ZStack {
            // **Sayma alanı.** Sayma ve çıkış hareketleri yalnızca bu katmana
            // bağlı. Daha önce bütün yığına bağlıydı ve üstteki düğmelerin
            // dokunuşlarını yutuyordu: fon sesi düğmesine basılamıyordu.
            ZStack {
                IsikDalgalari(tetik: sayi,
                              siddet: depo.ayarlar.zenDalgaSiddeti,
                              hiz: depo.ayarlar.zenDalgaHizi)
                DalgaAlani(motor: dalgalar, renk: tema.vurgu)
            }
            .contentShape(Rectangle())
            .gesture(hareket)
            .simultaneousGesture(
                LongPressGesture(minimumDuration: Self.cikisSuresi, maximumDistance: 40)
                    .onEnded { _ in zenCik() }
            )

            metinKatmani.allowsHitTesting(false)
            cikisHalkasi.allowsHitTesting(false)
            ipucuKatmani.allowsHitTesting(false)

            ustCubuk
        }
        // Tuval ile dokunma aynı koordinat uzayında olsun diye güvenli alan
        // burada, tek yerde yok sayılıyor; metin kendi payıyla içeride durur.
        .ignoresSafeArea()
        .background {
            GeometryReader { olcu in
                Color.clear
                    .onAppear { dalgalar.ekranBoyutu = olcu.size }
                    .onChange(of: olcu.size) { _, yeni in dalgalar.ekranBoyutu = yeni }
            }
            .ignoresSafeArea()
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .sheet(isPresented: $arkaSesAcik) { arkaSesSayfasi }
        .sheet(isPresented: $icsellestirmeAcik) { icsellestirmeSayfasi }
        .sheet(isPresented: $dalgaAyarAcik) { DalgaAyarSayfasi() }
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
            StokSesCalar.paylasilan.arkaBaslat(depo.ayarlar.zenArkaSes,
                                               seviye: depo.ayarlar.zenArkaSeviye)
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            haptikGorevi?.cancel()
            // Fon sesi zen ekranına aittir; çıkınca susar.
            StokSesCalar.paylasilan.arkaDurdur()
            Haptik.paylasilan.dalgaBitir()
            dalgalar.bosalt()
            UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
            depo.kaydetHemen()
        }
        .task {
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            withAnimation(.easeOut(duration: 0.8)) { ipucuGoster = false }
        }
    }

    // MARK: - Metin

    private var metinKatmani: some View {
        VStack(spacing: 0) {
            if kaynak == .vird, !virdBitti {
                Text("adım \(depo.virdDurumu.adimIndeksi + 1) / \(depo.aktifVird.adimSayisi)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(tema.ucuncuMetin)
                    .padding(.bottom, 14)
            }

            Spacer(minLength: 12)

            ZenMetni(
                arapca: depo.ayarlar.arapcaGoster ? arapca : "",
                okunus: okunus
            )
            .frame(maxHeight: .infinity)

            Spacer(minLength: 24)

            if virdBitti {
                VStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.green)
                    Text("Vird tamam")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(tema.metin)
                }
            } else {
                VStack(spacing: 2) {
                    Text("\(sayi)")
                        .font(.system(size: 92, weight: .ultraLight, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: Double(sayi)))
                        .animation(.snappy(duration: 0.18), value: sayi)
                        .foregroundStyle(tema.metin.opacity(0.9))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)

                    if kaynak == .vird, hedef > 0 {
                        Text("/ \(hedef)")
                            .font(.callout.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                }
            }

            IcsellestirmeSatiri(metin: icsellestirme)

            Spacer(minLength: 16)
        }
        .padding(.top, 66)
        .padding(.bottom, 48)
    }

    /// Uzun metinlerde yazıyı küçültür ki ekrana sığsın.
    private var arapcaBoyutu: CGFloat {
        switch arapca.count {
        case 0...18:   return 44
        case 19...45:  return 33
        case 46...110: return 25
        default:       return 20
        }
    }

    /// Ekranın üstündeki iki düğme.
    ///
    /// Zende sürükleme **saymak** için kullanılıyor; zikri kaydırarak
    /// değiştirmek bu yüzden mümkün değil. Onun yerine sağ üstte bir liste
    /// düğmesi var: zikri buradan seçersin, sayma hareketine dokunulmaz.
    private var ustCubuk: some View {
        VStack {
            HStack {
                arkaSesDugmesi
                DalgaAyarDugmesi(acik: $dalgaAyarAcik)
                Spacer()
                if !icsellestirme.isEmpty { icsellestirmeDugmesi }
                if kaynak == .zikir { zikirDugmesi }
            }
            Spacer()
        }
        .padding(.top, 6)
        .padding(.horizontal, 4)
    }

    private var icsellestirmeDugmesi: some View {
        Button {
            icsellestirmeAcik = true
        } label: {
            Image(systemName: "lightbulb")
                .font(.system(size: 15))
                .foregroundStyle(tema.ucuncuMetin)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Nasıl içselleştirebilirsin")
    }

    /// Klasik bir usul iddiası değil, kısa bir öneri: bu zikri çekerken zihinde
    /// neye odaklanılabileceğine dair.
    private var icsellestirmeSayfasi: some View {
        NavigationStack {
            ScrollView {
                Text(icsellestirme)
                    .font(.body)
                    .foregroundStyle(tema.metin)
                    .padding()
            }
            .navigationTitle("Bir öneri")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { icsellestirmeAcik = false }
                }
            }
        }
        .presentationDetents([.fraction(0.3), .medium])
    }

    private var zikirDugmesi: some View {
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

    /// Fon sesi düğmesi: sol üstte, ipucu gibi sönümlenmez — zen sırasında
    /// sesi kısmak isteyen ekrandan çıkmak zorunda kalmasın.
    private var arkaSesDugmesi: some View {
        Button {
            arkaSesAcik = true
        } label: {
            Image(systemName: depo.ayarlar.zenArkaSes == .kapali
                  ? "speaker.slash" : "speaker.wave.2")
                .font(.system(size: 15))
                .foregroundStyle(tema.ucuncuMetin)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
    }

    /// Fon sesi seçimi. Ayarlar ekranına gitmeye gerek kalmasın diye burada.
    private var arkaSesSayfasi: some View {
        NavigationStack {
            List {
                Group {
                    Section {
                        ForEach(ArkaSes.allCases) { ses in
                            Button {
                                depo.ayarlar.zenArkaSes = ses
                                StokSesCalar.paylasilan.arkaBaslat(ses, seviye: depo.ayarlar.zenArkaSeviye)
                                Haptik.paylasilan.secim()
                            } label: {
                                HStack {
                                    Text(ses.baslik).foregroundStyle(tema.metin)
                                    Spacer()
                                    if depo.ayarlar.zenArkaSes == ses {
                                        Image(systemName: "checkmark").foregroundStyle(tema.vurgu)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        Text("Fon sesi")
                    } footer: {
                        Text("Kayıt dikişsiz döngü olacak şekilde üretildi; sonu başına bağlanır, kesinti duyulmaz.")
                    }

                    if depo.ayarlar.zenArkaSes != .kapali {
                        Section("Seviye") {
                            Slider(value: $depo.ayarlar.zenArkaSeviye, in: 0...1) { editing in
                                if !editing {
                                    StokSesCalar.paylasilan.arkaSeviye(depo.ayarlar.zenArkaSeviye)
                                }
                            }
                            .onChange(of: depo.ayarlar.zenArkaSeviye) { _, yeni in
                                StokSesCalar.paylasilan.arkaSeviye(yeni)
                            }
                        }
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Fon sesi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { arkaSesAcik = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private var ipucuKatmani: some View {
        VStack {
            Spacer()
            if ipucuGoster {
                Text("çıkmak için basılı tut")
                    .font(.caption2)
                    .foregroundStyle(tema.ucuncuMetin)
                    .transition(.opacity)
            }
        }
        .padding(.bottom, 46)
    }

    /// Çıkış için basılı tutarken parmağın altında dolan halka.
    private var cikisHalkasi: some View {
        TimelineView(.animation(paused: basmaBaslangici == nil)) { zaman in
            Canvas { baglam, _ in
                guard let bas = basmaBaslangici else { return }
                let oran = min(1, zaman.date.timeIntervalSince(bas) / Self.cikisSuresi)
                guard oran > 0.15 else { return }

                var yol = Path()
                yol.addArc(center: basmaNoktasi, radius: 32,
                           startAngle: .degrees(-90),
                           endAngle: .degrees(-90 + 360 * oran),
                           clockwise: false)
                baglam.stroke(yol, with: .color(tema.vurgu.opacity(0.45)),
                              style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
        }
    }

    // MARK: - Hareketler

    /// Tek bir sürükleme hareketi hem dokunmayı hem kaydırmayı karşılar.
    /// Dokunma modunda parmak kalkınca sayılır; sürükleme modunda parmak
    /// kayarken hem iz bırakılır hem de eşiği geçtikçe sayılır.
    private var hareket: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { deger in
                if basmaBaslangici == nil {
                    basmaBaslangici = Date()
                    basmaNoktasi = deger.startLocation
                    sonIzNoktasi = deger.startLocation
                    suruklemeTabani = 0
                    flickSayildi = false
                }
                guard depo.ayarlar.saymaModu == .surukleme else { return }
                izBirak(deger.location)
                suruklemeSay(deger)
            }
            .onEnded { deger in
                let sure = Date().timeIntervalSince(basmaBaslangici ?? Date())
                basmaBaslangici = nil
                sonIzNoktasi = nil
                suruklemeTabani = 0
                flickSayildi = false

                guard !cikiliyor, depo.ayarlar.saymaModu == .dokunma else { return }
                guard sure < Self.cikisSuresi else { return }
                guard hypot(deger.translation.width, deger.translation.height) < 28 else { return }
                ileri(deger.location)
            }
    }

    /// Parmağın ardında bırakılan iz halkaları.
    private func izBirak(_ nokta: CGPoint) {
        let onceki = sonIzNoktasi ?? nokta
        guard hypot(nokta.x - onceki.x, nokta.y - onceki.y) >= 15 else { return }
        sonIzNoktasi = nokta
        dalgalar.ekle(nokta, guc: DalgaMotoru.izGucu, iz: true)
        haptikDonguBaslat()
    }

    /// Sayaç ekranındakiyle aynı kaydırma kuralları.
    private func suruklemeSay(_ deger: DragGesture.Value) {
        let esik = max(12, depo.ayarlar.suruklemeEsigi)

        guard depo.ayarlar.suruklemeCoklu else {
            guard !flickSayildi else { return }
            let yer = deger.translation.height
            if yer <= -esik {
                flickSayildi = true
                yukariHareket(deger.location)
            } else if yer >= esik {
                flickSayildi = true
                asagiHareket(deger.location)
            }
            return
        }

        var yer = deger.translation.height - suruklemeTabani
        var guvenlik = 0
        while yer <= -esik, guvenlik < 40 {
            yukariHareket(deger.location)
            suruklemeTabani -= esik
            yer += esik
            guvenlik += 1
        }
        while yer >= esik, guvenlik < 40 {
            asagiHareket(deger.location)
            suruklemeTabani += esik
            yer -= esik
            guvenlik += 1
        }
    }

    private func yukariHareket(_ nokta: CGPoint) {
        if depo.ayarlar.suruklemeTersCevir { geri(nokta) } else { ileri(nokta) }
    }

    private func asagiHareket(_ nokta: CGPoint) {
        if depo.ayarlar.suruklemeTersCevir { ileri(nokta) } else { geri(nokta) }
    }

    private func zenCik() {
        guard !cikiliyor else { return }
        cikiliyor = true
        basmaBaslangici = nil
        Haptik.paylasilan.secim()
        kapat()
    }

    // MARK: - Sayma

    private func ileri(_ nokta: CGPoint) {
        let sonuc: VurusSonucu

        switch kaynak {
        case .zikir:
            sonuc = depo.artir(zikir)

        case .vird:
            guard !depo.virdDurumu.tamamlandi,
                  let adim, depo.virdDurumu.adimSayaci < adim.adet else { return }
            sonuc = depo.virdArtir()
        }

        sesVeTitresim(sonuc)
        dalgalar.ekle(nokta, guc: dalgaGucu(sonuc))
        haptikDonguBaslat()

        // Zende düğme yok: adım dolunca bir sonrakine kendiliğinden geçilir.
        if kaynak == .vird, sonuc == .hedef {
            depo.virdSonraki()
        }
    }

    private func geri(_ nokta: CGPoint) {
        let oldu: Bool
        switch kaynak {
        case .zikir: oldu = depo.azalt(zikir)
        case .vird:  oldu = depo.virdAzalt()
        }
        guard oldu else { return }

        StokSesCalar.vurusCal(depo.ayarlar)
        if depo.ayarlar.geriSayimTitresimi {
            Haptik.paylasilan.geriVurus(depo.ayarlar.vurusTitresimi)
        }
        dalgalar.ekle(nokta, guc: 0.7)
        haptikDonguBaslat()
    }

    private func sesVeTitresim(_ sonuc: VurusSonucu) {
        StokSesCalar.vurusCal(depo.ayarlar)

        switch sonuc {
        case .normal:
            Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
        case .doruk:
            Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
        case .hedef:
            if depo.ayarlar.hedefteTitresim {
                Haptik.paylasilan.hedefTamamlandi()
            } else {
                Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            }
        }
    }

    private func dalgaGucu(_ sonuc: VurusSonucu) -> Double {
        switch sonuc {
        case .normal: return 1.0
        case .doruk:  return 1.7
        case .hedef:  return 2.3
        }
    }

    // MARK: - Dalga titreşimi

    /// Dalgalar yaşadığı sürece titreşim motorunu besleyen döngü.
    /// `Haptik.dalgaBasla()` sessiz bir sürekli titreşim başlatır; buradan
    /// saniyede ~25 kez gönderilen şiddet onu dalgayla birlikte kabartıp
    /// söndürür. Enerji bitince döngü kendini kapatır.
    private func haptikDonguBaslat() {
        guard depo.ayarlar.zenDalgaTitresimi,
              depo.ayarlar.vurusTitresimi != .kapali,
              haptikGorevi == nil else { return }

        haptikGorevi = Task { @MainActor in
            Haptik.paylasilan.dalgaBasla()
            defer {
                Haptik.paylasilan.dalgaBitir()
                haptikGorevi = nil
            }
            while !Task.isCancelled {
                let carpan = Double(depo.ayarlar.vurusTitresimi.yogunluk)
                Haptik.paylasilan.dalgaSeviyesi(dalgalar.titresimSeviyesi(Date()) * carpan)
                if !dalgalar.canliVar { break }
                try? await Task.sleep(nanoseconds: 40_000_000)
            }
        }
    }
}

#Preview {
    ZenGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}

/// Zen ekranının metni: Arapça ve okunuş. Kaydırma yok (metin katmanı dokunuş
/// almıyor, bütün ekran sayma alanı), bu yüzden uzun metinler — Âyetü'l-Kürsî
/// gibi — sığana kadar küçültülüyor. `ViewThatFits` büyükten küçüğe dener,
/// verilen yüksekliğe sığan ilk ölçeği seçer.
struct ZenMetni: View {
    @Environment(\.tema) private var tema

    let arapca: String
    let okunus: String

    private static let olcekler: [CGFloat] = [1, 0.88, 0.76, 0.66, 0.57, 0.49, 0.42, 0.36]

    private var arapcaBoyutu: CGFloat {
        switch arapca.count {
        case 0...18:    return 40
        case 19...45:   return 30
        case 46...110:  return 24
        default:        return 22
        }
    }

    private var okunusBoyutu: CGFloat {
        okunus.count + arapca.count <= 160 ? 20 : 18
    }

    var body: some View {
        ViewThatFits(in: .vertical) {
            ForEach(Self.olcekler, id: \.self) { olcek in
                blok(olcek)
            }
        }
    }

    private func blok(_ olcek: CGFloat) -> some View {
        VStack(spacing: 16 * olcek) {
            if !arapca.isEmpty {
                ArapcaMetin(metin: arapca, boyut: arapcaBoyutu * olcek)
                    .padding(.horizontal, 20)
            }
            if !okunus.isEmpty {
                Text(okunus)
                    .font(.system(size: okunusBoyutu * olcek))
                    .foregroundStyle(tema.metin)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// Zen ve metronom ekranlarında içselleştirme önerisi. Ekranda sürekli durmaz:
/// bir süre çektikten sonra belirir, birkaç saniye kalır, söner; sonra uzunca
/// bir aradan sonra yine. Yeri baştan ayrılıyor ki cümle belirip kaybolurken
/// sayı kıpırdamasın. Metin değişince (başka zikir, sonraki vird adımı) döngü
/// baştan başlar.
struct IcsellestirmeSatiri: View {
    @Environment(\.tema) private var tema
    let metin: String

    @State private var goster = false

    var body: some View {
        if !metin.isEmpty {
            Text(metin)
                .font(.footnote.italic())
                .foregroundStyle(tema.ikincilMetin)
                .multilineTextAlignment(.center)
                // Uzun cümle ayrılan yere sığana kadar küçülür, kesilmez.
                .lineLimit(5)
                .minimumScaleFactor(0.5)
                .padding(.horizontal, 28)
                .frame(maxWidth: .infinity)
                .frame(height: 72)
                .padding(.top, 14)
                .opacity(goster ? 1 : 0)
                .task(id: metin) { await dongu() }
        }
    }

    private func dongu() async {
        goster = false
        var bekleme: UInt64 = 20
        while !Task.isCancelled {
            try? await Task.sleep(nanoseconds: bekleme * 1_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 1.2)) { goster = true }
            try? await Task.sleep(nanoseconds: 10_000_000_000)
            withAnimation(.easeInOut(duration: 1.6)) { goster = false }
            bekleme = 75
        }
    }
}
