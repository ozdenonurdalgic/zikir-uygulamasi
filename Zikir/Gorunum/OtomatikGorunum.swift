import SwiftUI
import UIKit

/// Otomatik zikir — kişi elle çekmez; ritim motoru belirlenen tempoda sesi ve
/// titreşimi verir, sayaç kendiliğinden ilerler.
///
/// Zen ekranıyla aynı havayı taşır: sade zemin, her vuruşta ortadan yayılan su
/// halkaları, görünürde düğme yok. Kontroller ekrana dokununca açılan bir
/// panelde durur, çıkmak için basılı tutulur.
///
/// **İki kaynaktan biriyle çalışır** (zen ekranıyla aynı `ZenKaynagi`):
/// `.zikir` seçili zikri kendi hedefine kadar sürer; `.vird` aktif virdin
/// bulunulan adımını sürer, adım dolunca kendiliğinden bir sonrakine geçer ve
/// yalnızca vird bitince durur.
struct OtomatikGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @Environment(\.scenePhase) private var asama
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var ritim = Ritim()
    @StateObject private var dalgalar = DalgaMotoru()

    let kaynak: ZenKaynagi

    init(kaynak: ZenKaynagi = .zikir) {
        self.kaynak = kaynak
    }

    private static let cikisSuresi: Double = 0.9

    @State private var panelAcik = true
    @State private var vurusVakitleri: [Date] = []
    @State private var nabiz: CGFloat = 1
    @State private var basmaBaslangici: Date?
    @State private var basmaNoktasi: CGPoint = .zero
    @State private var cikiliyor = false
    @State private var ipucuGoster = true
    @State private var dalgaAyarAcik = false

    private var zikir: Zikir { depo.seciliZikir }
    private var adim: VirdAdimi? { depo.virdAdimi }

    private var arapca: String {
        kaynak == .vird ? (adim?.arapca ?? "") : zikir.arapca
    }

    private var adimZikri: Zikir? { adim?.zikirID.flatMap { depo.zikir($0) } }

    private var okunus: String {
        guard kaynak == .vird else { return zikir.gosterilecekOkunus }
        if let tam = adimZikri?.okunusTam, !tam.isEmpty { return tam }
        return adim?.okunus ?? ""
    }

    /// Bu zikri çekerken zihinde neye odaklanılabileceğine dair kısa öneri.
    private var icsellestirme: String {
        kaynak == .vird ? (adimZikri?.icsellestirme ?? "") : zikir.icsellestirme
    }

    private var sayi: Int {
        kaynak == .vird ? depo.virdDurumu.adimSayaci : depo.sayac(zikir.id)
    }

    private var hedef: Int {
        kaynak == .vird ? (adim?.adet ?? 0) : zikir.hedef
    }

    /// Sayının altındaki satır: zikirde devir ("devir 100 · 12. devir",
    /// ayardan kapatılabilir), virdde adımın adedi.
    private var devirSatiri: String? {
        guard hedef > 0 else { return nil }
        if kaynak == .vird { return "/ \(hedef)" }
        return depo.ayarlar.devirGoster ? zikir.devirSatiri(sayi) : nil
    }

    /// Vird kaynağında hangi adımdayız — ekranda küçük bir sıra göstergesi.
    private var adimSirasi: String? {
        guard kaynak == .vird else { return nil }
        return "adım \(depo.virdDurumu.adimIndeksi + 1)/\(depo.aktifVird.adimSayisi)"
    }

    var body: some View {
        ZStack {
            // **Dokunma alanı.** Yalnızca zemin + dalgalar buraya bağlı;
            // kontrol paneli (özellikle tempo kaydırıcısı) bütün yığına
            // bağlıydığında sürüklemesini yutuyordu — bkz. `ZenGorunum`'daki
            // aynı gerekçe.
            ZStack {
                // Her vuruşta sayı artar; yüzey tempoyla birlikte nefes alır.
                IsikDalgalari(tetik: sayi,
                              siddet: depo.ayarlar.zenDalgaSiddeti,
                              hiz: depo.ayarlar.zenDalgaHizi)
                DalgaAlani(motor: dalgalar, renk: tema.vurgu)
            }
            .contentShape(Rectangle())
            .gesture(dokunma)
            .simultaneousGesture(
                LongPressGesture(minimumDuration: Self.cikisSuresi, maximumDistance: 40)
                    .onEnded { _ in cik() }
            )

            metinKatmani.allowsHitTesting(false)
            cikisHalkasi.allowsHitTesting(false)

            // Zen'deki gibi: köşede soluk bir düğme, ekranın sadeliğini bozmadan.
            VStack {
                HStack(spacing: 0) {
                    FonSesiDugmesi()
                    DalgaAyarDugmesi(acik: $dalgaAyarAcik)
                    Spacer()
                }
                Spacer()
            }
            .padding(.top, 6)
            .padding(.horizontal, 4)

            VStack {
                Spacer()
                if panelAcik {
                    kontrolPaneli
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                } else if ipucuGoster {
                    ipucu.transition(.opacity)
                }
            }
        }
        .ignoresSafeArea()
        .background {
            GeometryReader { olcu in
                Color.clear
                    .onAppear { dalgalar.ekranBoyutu = olcu.size }
                    .onChange(of: olcu.size) { _, yeni in dalgalar.ekranBoyutu = yeni }
            }
            .ignoresSafeArea()
        }
        .fonSesi()
        .statusBarHidden(true)
        .sheet(isPresented: $dalgaAyarAcik) { DalgaAyarSayfasi() }
        .persistentSystemOverlays(.hidden)
        .onAppear {
            if kaynak == .vird { depo.virdiHazirla() }
            Haptik.paylasilan.hazirla()
            StokSesCalar.gerekirseHazirla(depo.ayarlar, zorla: depo.ayarlar.otomatikSes)
            UIApplication.shared.isIdleTimerDisabled = true
            // Kapanış yalnızca sınıfları yakalar; görünüm yakalansaydı ritim
            // ile görünüm birbirini tutar ve ikisi de serbest kalmazdı.
            ritim.vurus = { [depo, dalgalar, kaynak] in Self.vurusIsle(depo, dalgalar, kaynak) }
            // Kilit ekranındaki başlat / durdur düğmeleri.
            ArkaPlanRitim.paylasilan.baslatIstegi = { [ritim, depo] in
                guard !ritim.calisiyor else { return }
                Self.ritmiBaslat(ritim, depo)
            }
            ArkaPlanRitim.paylasilan.durdurIstegi = { [ritim] in ritim.durdur() }
        }
        .onDisappear {
            ritim.durdur()
            ArkaPlanRitim.paylasilan.kapat()
            dalgalar.bosalt()
            UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
            depo.acikOturumlariKapat()
            depo.kaydetHemen()
        }
        .onChange(of: asama) { _, yeni in
            // Ses açıkken ritim arka planda sürer (bkz. ArkaPlanRitim). Ses
            // kapalıysa arka planda duyulacak ya da hissedilecek hiçbir şey
            // kalmıyor (titreşim arka planda çalmaz); sessizce saymak yerine dur.
            if yeni == .background, !ArkaPlanRitim.paylasilan.caliyor { ritim.durdur() }
        }
        .onChange(of: ritim.calisiyor) { _, calisiyor in
            if !calisiyor { ArkaPlanRitim.paylasilan.duraklat() }
        }
        .onChange(of: ritim.vurusSayisi) { _, _ in nabizAt() }
        .onChange(of: depo.ayarlar.otomatikSes) { _, acik in
            StokSesCalar.gerekirseHazirla(depo.ayarlar, zorla: acik)
            // Ses çalışırken açılıp kapatılırsa arka plan desteği de ona uysun.
            if acik, ritim.calisiyor { ArkaPlanRitim.paylasilan.basla() }
            if !acik { ArkaPlanRitim.paylasilan.duraklat() }
        }
        .task {
            try? await Task.sleep(nanoseconds: 6_000_000_000)
            withAnimation(.easeOut(duration: 0.8)) { ipucuGoster = false }
        }
    }

    // MARK: - Metin

    private var metinKatmani: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 12)

            // Zen'deki gibi: meal yok, uzun metin sığana kadar küçülür.
            ZenMetni(
                arapca: depo.ayarlar.arapcaGoster ? arapca : "",
                okunus: okunus
            )
            .frame(maxHeight: .infinity)

            Spacer(minLength: 20)

            VStack(spacing: 4) {
                Text("\(sayi)")
                    .font(.system(size: 88, weight: .ultraLight, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(sayi)))
                    .animation(.snappy(duration: 0.18), value: sayi)
                    .foregroundStyle(tema.metin.opacity(0.9))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .scaleEffect(nabiz)

                if let satir = devirSatiri {
                    Text(satir)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }

                if let adimSirasi {
                    Text(adimSirasi)
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.ucuncuMetin)
                }

                if ritim.calisiyor {
                    Text("\(Int(ritim.anlikTempo.rounded())) / dk")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.vurgu)
                        .padding(.top, 4)
                }
            }

            IcsellestirmeSatiri(metin: icsellestirme)

            Spacer(minLength: 24)
        }
        .padding(.top, 70)
        .padding(.bottom, 150)
    }

    private var arapcaBoyutu: CGFloat {
        switch arapca.count {
        case 0...18:   return 40
        case 19...45:  return 30
        case 46...110: return 23
        default:       return 19
        }
    }

    private var ipucu: some View {
        Text(ritim.calisiyor ? "ayar için dokun · çıkmak için basılı tut"
                             : "başlatmak için dokun · çıkmak için basılı tut")
            .font(.caption2)
            .foregroundStyle(tema.ucuncuMetin)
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

    // MARK: - Kontrol paneli

    private var kontrolPaneli: some View {
        VStack(spacing: 16) {
            Button {
                baslatDurdur()
            } label: {
                Label(ritim.calisiyor ? "Durdur" : "Başlat",
                      systemImage: ritim.calisiyor ? "stop.fill" : "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
            }
            .buttonStyle(.borderedProminent)
            .tint(ritim.calisiyor ? .red : tema.vurgu)

            VStack(spacing: 6) {
                HStack {
                    Text("Tempo")
                        .font(.subheadline)
                        .foregroundStyle(tema.ikincilMetin)
                    Spacer()
                    Text("\(Int(depo.ayarlar.otomatikTempo.rounded())) / dk")
                        .font(.subheadline.monospacedDigit().weight(.medium))
                        .foregroundStyle(tema.vurgu)
                }
                HStack(spacing: 12) {
                    Slider(
                        value: $depo.ayarlar.otomatikTempo,
                        in: Ritim.enDusukTempo...Ritim.enYuksekTempo,
                        step: 1
                    ) { duzenleniyor in
                        if !duzenleniyor { ritim.tempoDegistir(depo.ayarlar.otomatikTempo) }
                    }
                    Button {
                        ritmiVur()
                    } label: {
                        Image(systemName: "hand.tap")
                            .frame(width: 38, height: 32)
                    }
                    .buttonStyle(.bordered)
                }
            }

            HStack(spacing: 10) {
                anahtar("speaker.wave.2", "Ses", $depo.ayarlar.otomatikSes)
                anahtar("waveform", "Titreşim", $depo.ayarlar.otomatikTitresim)
                anahtar("hare", "Hızlanma", $depo.ayarlar.otomatikHizlanma)
            }

            if depo.ayarlar.otomatikHizlanma {
                VStack(spacing: 6) {
                    HStack {
                        Text("Varış \(Int(depo.ayarlar.otomatikVarisTempo.rounded())) / dk")
                        Spacer()
                        Text("\(Int(depo.ayarlar.otomatikHizlanmaDakika.rounded())) dk'da")
                    }
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(tema.ucuncuMetin)

                    Slider(value: $depo.ayarlar.otomatikVarisTempo,
                           in: Ritim.enDusukTempo...Ritim.enYuksekTempo, step: 1)
                    Slider(value: $depo.ayarlar.otomatikHizlanmaDakika, in: 1...20, step: 1)
                }
            }
        }
        .padding(18)
        .background(tema.kart.opacity(0.96), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 42)
    }

    private func anahtar(_ simge: String, _ ad: String, _ baglanti: Binding<Bool>) -> some View {
        Button {
            baglanti.wrappedValue.toggle()
            Haptik.paylasilan.secim()
        } label: {
            VStack(spacing: 4) {
                Image(systemName: simge)
                    .font(.subheadline)
                Text(ad)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(
                baglanti.wrappedValue ? tema.vurgu.opacity(0.18) : tema.dolgu,
                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
            )
            .foregroundStyle(baglanti.wrappedValue ? tema.vurgu : tema.ucuncuMetin)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hareketler

    private var dokunma: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { deger in
                if basmaBaslangici == nil {
                    basmaBaslangici = Date()
                    basmaNoktasi = deger.startLocation
                }
            }
            .onEnded { deger in
                let sure = Date().timeIntervalSince(basmaBaslangici ?? Date())
                basmaBaslangici = nil
                guard !cikiliyor, sure < Self.cikisSuresi else { return }
                guard hypot(deger.translation.width, deger.translation.height) < 28 else { return }
                withAnimation(.easeOut(duration: 0.22)) { panelAcik.toggle() }
            }
    }

    private func cik() {
        guard !cikiliyor else { return }
        cikiliyor = true
        basmaBaslangici = nil
        ritim.durdur()
        Haptik.paylasilan.secim()
        kapat()
    }

    // MARK: - Ritim

    /// Bir vuruş: sayacı artırır, sesi ve titreşimi verir, ortadan bir dalga
    /// başlatır. Hedefe varıldıysa `false` döner ve ritim durur.
    ///
    /// `static` olması bilerek: ritmin tuttuğu kapanış görünümü yakalamasın.
    @MainActor
    /// Ritim motorunun her vuruşta çağırdığı işleyici. `false` dönerse ritim
    /// durur.
    ///
    /// Vird kaynağında adım dolunca **durmaz**: bir sonraki adıma geçip devam
    /// eder. Yalnızca virdin tamamı bitince durur. Zikir kaynağında ise hedefe
    /// varınca durur — orada devam edecek bir sonraki adım yok.
    private static func vurusIsle(_ depo: ZikirDepo, _ dalgalar: DalgaMotoru,
                                  _ kaynak: ZenKaynagi) -> Bool {
        let sonuc: VurusSonucu
        switch kaynak {
        case .zikir:
            sonuc = depo.artir(depo.seciliZikir)
        case .vird:
            guard !depo.virdDurumu.tamamlandi,
                  let adim = depo.virdAdimi,
                  depo.virdDurumu.adimSayaci < adim.adet
            else { return false }
            sonuc = depo.virdArtir()
        }

        let kilitAltSatiri: String
        switch kaynak {
        case .vird:
            let adet = depo.virdAdimi?.adet ?? 0
            let s = depo.virdDurumu.adimSayaci
            kilitAltSatiri = adet > 0 ? "\(s) / \(adet)" : "\(s)"
        case .zikir:
            let z = depo.seciliZikir
            let s = depo.sayac(z.id)
            kilitAltSatiri = z.hedef > 0 && depo.ayarlar.devirGoster
                ? "\(s) · \(z.devirSatiri(s))" : "\(s)"
        }
        ArkaPlanRitim.paylasilan.bilgiGuncelle(
            baslik: kaynak == .vird ? (depo.virdAdimi?.okunus ?? depo.aktifVird.baslik) : depo.seciliZikir.gosterilecekOkunus,
            altSatir: kilitAltSatiri
        )

        if depo.ayarlar.otomatikSes {
            var ses = depo.ayarlar
            ses.sesAcik = true          // otomatik modun kendi anahtarı geçerli
            StokSesCalar.vurusCal(ses)
        }

        if depo.ayarlar.otomatikTitresim {
            switch sonuc {
            case .normal: Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
            case .doruk:  Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            case .hedef:  Haptik.paylasilan.hedefTamamlandi()
            }
        }

        switch sonuc {
        case .normal: dalgalar.merkezdenEkle(guc: 0.9)
        case .doruk:  dalgalar.merkezdenEkle(guc: 1.7)
        case .hedef:  dalgalar.merkezdenEkle(guc: 2.3)
        }

        guard sonuc == .hedef else { return true }

        switch kaynak {
        case .zikir:
            // Devir bitti: özel titreşim ve dalga devri belli etti; metronom
            // durmaz, bir sonraki devre akar (binlerce çekerken her 100'de
            // durması istenmez).
            return true
        case .vird:
            // Adım doldu: sonrakine geç ve sürmeye devam et. Son adımdıysa
            // virdSonraki() virdi tamamlar, o zaman da dururuz.
            depo.virdSonraki()
            return !depo.virdDurumu.tamamlandi
        }
    }

    private func baslatDurdur() {
        Haptik.paylasilan.secim()
        if ritim.calisiyor {
            ritim.durdur()
            return
        }
        Self.ritmiBaslat(ritim, depo)
        // Başlayınca panel çekilsin, ekran sadeleşsin.
        withAnimation(.easeOut(duration: 0.4).delay(0.6)) { panelAcik = false }
    }

    /// Ritmi ayarlardaki tempoyla başlatır; ses açıksa arka plana da hazırlar.
    /// Hem ekrandaki düğme hem kilit ekranı buradan geçer.
    private static func ritmiBaslat(_ ritim: Ritim, _ depo: ZikirDepo) {
        let hizlanma = depo.ayarlar.otomatikHizlanma
        ritim.baslat(
            tempo: depo.ayarlar.otomatikTempo,
            varis: hizlanma ? depo.ayarlar.otomatikVarisTempo : nil,
            hizlanmaSuresi: hizlanma ? depo.ayarlar.otomatikHizlanmaDakika * 60 : 0
        )
        if depo.ayarlar.otomatikSes { ArkaPlanRitim.paylasilan.basla() }
    }

    /// Ekrana vurulan ritmi tempoya çevirir.
    private func ritmiVur() {
        let simdi = Date()
        if let son = vurusVakitleri.last, simdi.timeIntervalSince(son) > 3 {
            vurusVakitleri.removeAll()
        }
        vurusVakitleri.append(simdi)
        if vurusVakitleri.count > 5 { vurusVakitleri.removeFirst() }
        Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)

        guard vurusVakitleri.count >= 2 else { return }
        var toplam: TimeInterval = 0
        for i in 1..<vurusVakitleri.count {
            toplam += vurusVakitleri[i].timeIntervalSince(vurusVakitleri[i - 1])
        }
        let ortalama = toplam / Double(vurusVakitleri.count - 1)
        guard ortalama > 0.2 else { return }

        let tempo = min(Ritim.enYuksekTempo, max(Ritim.enDusukTempo, 60 / ortalama))
        depo.ayarlar.otomatikTempo = tempo.rounded()
        ritim.tempoDegistir(tempo)
    }

    private func nabizAt() {
        withAnimation(.easeOut(duration: 0.07)) { nabiz = 1.05 }
        withAnimation(.easeOut(duration: 0.18).delay(0.07)) { nabiz = 1 }
    }
}

#Preview {
    OtomatikGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}
