import SwiftUI
import Foundation
import UIKit

// MARK: - Dalga

/// Ekrana dokununca doğan tek bir su halkası.
private struct Dalga: Identifiable {
    let id = UUID()
    let merkez: CGPoint
    let dogum: Date
    /// Doruk ve hedef vuruşlarında daha güçlü (daha parlak, daha uzun yaşayan) dalga.
    let guc: Double
}

// MARK: - Zen görünümü

/// Zikir ekranının sade hâli.
///
/// Ekranda yalnızca zikrin **Arapçası**, **okunuşu**, **anlamı** ve **kaçıncı
/// çekildiği** durur; başlık çubuğu, sekmeler, düğmeler yoktur. Dokunulan
/// yerden su halkaları yayılır, ekranın kenarına çarpınca geri döner ve
/// sönene kadar devam eder. Çıkmak için ekrana basılı tutulur.
///
/// **Yansıma nasıl çiziliyor:** dalga denklemi çözülmüyor; "görüntü kaynağı"
/// (method of images) yöntemi kullanılıyor. Bir dalganın kenardan yansıması,
/// kenarın öteki tarafındaki aynalanmış bir noktadan aynı anda çıkmış dalgayla
/// birebir aynıdır. Dört kenar + dört köşe için aynalanmış merkezler
/// hesaplanıp aynı yarıçapla, azaltılmış genlikle çizilince yansıma bedavaya
/// gelir. Ekranı kesmeyen halkalar hiç çizilmez.
struct ZenGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    // Dalga ayarları
    private static let hiz: Double = 330            // punto / saniye
    private static let sonumTau: Double = 1.8       // sönüm zaman sabiti (saniye)
    private static let omur: Double = 5.5           // bir dalganın ömrü (saniye)
    private static let halkaAraligi: CGFloat = 26   // peş peşe gelen halkaların arası
    private static let kenarYansimasi: Double = 0.60
    private static let koseYansimasi: Double = 0.36
    private static let enFazlaDalga = 14
    private static let cikisSuresi: Double = 0.9    // basılı tutunca çıkış

    @State private var dalgalar: [Dalga] = []
    @State private var temizlikGorevi: Task<Void, Never>?
    @State private var basmaBaslangici: Date?
    @State private var basmaNoktasi: CGPoint = .zero
    @State private var cikiliyor = false
    @State private var ipucuGoster = true

    private var zikir: Zikir { depo.seciliZikir }
    private var sayi: Int { depo.sayac(zikir.id) }

    var body: some View {
        ZStack {
            tema.zemin
            dalgaKatmani
            metinKatmani.allowsHitTesting(false)
            ipucuKatmani.allowsHitTesting(false)
        }
        // Tuval ile dokunma aynı koordinat uzayında olsun diye güvenli alan
        // burada, tek yerde yok sayılıyor; metin kendi payıyla içeride durur.
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .gesture(dokunmaHareketi)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: Self.cikisSuresi, maximumDistance: 40)
                .onEnded { _ in zenCik() }
        )
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear {
            Haptik.paylasilan.hazirla()
            TespihSesi.paylasilan.hazirla()
            TespihSesi.paylasilan.guncelle(SesParametreleri(ayarlar: depo.ayarlar))
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            temizlikGorevi?.cancel()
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
            Spacer(minLength: 12)

            VStack(spacing: 18) {
                if !zikir.arapca.isEmpty {
                    ArapcaMetin(metin: zikir.arapca, boyut: arapcaBoyutu)
                        .padding(.horizontal, 26)
                }

                Text(zikir.okunus)
                    .font(.title3)
                    .foregroundStyle(tema.metin.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                if !zikir.anlam.isEmpty {
                    Text(zikir.anlam)
                        .font(.footnote)
                        .foregroundStyle(tema.ikincilMetin)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 36)
                }
            }

            Spacer(minLength: 24)

            Text("\(sayi)")
                .font(.system(size: 92, weight: .ultraLight, design: .rounded))
                .monospacedDigit()
                .contentTransition(.numericText(value: Double(sayi)))
                .animation(.snappy(duration: 0.18), value: sayi)
                .foregroundStyle(tema.metin.opacity(0.9))
                .minimumScaleFactor(0.5)
                .lineLimit(1)

            Spacer(minLength: 30)
        }
        .padding(.top, 66)
        .padding(.bottom, 48)
    }

    /// Uzun metinlerde yazıyı küçültür ki ekrana sığsın.
    private var arapcaBoyutu: CGFloat {
        switch zikir.arapca.count {
        case 0...18:   return 44
        case 19...45:  return 33
        case 46...110: return 25
        default:       return 20
        }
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

    // MARK: - Dalgalar

    private var dalgaKatmani: some View {
        TimelineView(.animation(paused: dalgalar.isEmpty && basmaBaslangici == nil)) { zaman in
            Canvas { baglam, boyut in
                cizim(&baglam, boyut: boyut, an: zaman.date)
            }
        }
    }

    private func cizim(_ baglam: inout GraphicsContext, boyut: CGSize, an: Date) {
        let renk = tema.vurgu

        for dalga in dalgalar {
            let yas = an.timeIntervalSince(dalga.dogum)
            guard yas >= 0, yas < Self.omur else { continue }

            let sonum = exp(-yas / Self.sonumTau) * dalga.guc
            guard sonum > 0.02 else { continue }

            // Suya düşen damlanın ilk parlaması.
            if yas < 0.55 {
                let kalan = 1 - yas / 0.55
                let r = CGFloat(26 + 90 * (1 - kalan)) * CGFloat(min(1.6, dalga.guc))
                let cerceve = CGRect(x: dalga.merkez.x - r, y: dalga.merkez.y - r,
                                     width: r * 2, height: r * 2)
                baglam.fill(
                    Path(ellipseIn: cerceve),
                    with: .radialGradient(
                        Gradient(colors: [renk.opacity(0.20 * kalan), renk.opacity(0)]),
                        center: dalga.merkez, startRadius: 0, endRadius: r
                    )
                )
            }

            let yaricap = CGFloat(yas * Self.hiz)
            for (kaynak, katsayi) in kaynaklar(dalga.merkez, boyut) {
                halkaCiz(&baglam, merkez: kaynak, yaricap: yaricap,
                         guc: sonum * katsayi, boyut: boyut, renk: renk)
            }
        }

        // Çıkış için basılı tutarken dolan halka.
        if let bas = basmaBaslangici {
            let oran = min(1, an.timeIntervalSince(bas) / Self.cikisSuresi)
            if oran > 0.15 {
                var yol = Path()
                yol.addArc(center: basmaNoktasi, radius: 32,
                           startAngle: .degrees(-90),
                           endAngle: .degrees(-90 + 360 * oran),
                           clockwise: false)
                baglam.stroke(yol, with: .color(renk.opacity(0.45)),
                              style: StrokeStyle(lineWidth: 3, lineCap: .round))
            }
        }
    }

    /// Dalganın gerçek merkezi + kenar ve köşe yansımalarının aynalanmış
    /// merkezleri. Her biri (nokta, güç katsayısı) çifti olarak döner.
    private func kaynaklar(_ p: CGPoint, _ boyut: CGSize) -> [(CGPoint, Double)] {
        let ke = Self.kenarYansimasi
        let ko = Self.koseYansimasi
        let solX = -p.x
        let sagX = 2 * boyut.width - p.x
        let ustY = -p.y
        let altY = 2 * boyut.height - p.y

        return [
            (p, 1.0),
            (CGPoint(x: solX,  y: p.y),  ke),
            (CGPoint(x: sagX,  y: p.y),  ke),
            (CGPoint(x: p.x,   y: ustY), ke),
            (CGPoint(x: p.x,   y: altY), ke),
            (CGPoint(x: solX,  y: ustY), ko),
            (CGPoint(x: sagX,  y: ustY), ko),
            (CGPoint(x: solX,  y: altY), ko),
            (CGPoint(x: sagX,  y: altY), ko)
        ]
    }

    /// Bir kaynağın peş peşe gelen üç halkasını çizer.
    private func halkaCiz(_ baglam: inout GraphicsContext, merkez: CGPoint, yaricap: CGFloat,
                          guc: Double, boyut: CGSize, renk: Color) {
        guard guc > 0.02 else { return }

        for i in 0..<3 {
            let r = yaricap - CGFloat(i) * Self.halkaAraligi
            guard r > 3, halkaGorunur(merkez: merkez, yaricap: r, boyut: boyut) else { continue }

            // Halka büyüdükçe enerji çevreye yayılır, genlik düşer.
            let yayilma = 1 / (1 + Double(r) / 240)
            let opaklik = min(0.85, guc * yayilma * (1 - Double(i) * 0.32))
            guard opaklik > 0.015 else { continue }

            let cerceve = CGRect(x: merkez.x - r, y: merkez.y - r, width: r * 2, height: r * 2)
            baglam.stroke(
                Path(ellipseIn: cerceve),
                with: .color(renk.opacity(opaklik)),
                lineWidth: max(0.8, 2.6 - CGFloat(i) * 0.7)
            )
        }
    }

    /// Halka ekranı kesiyor mu? Kesmiyorsa hiç çizilmez — yansımaların çoğu
    /// zamanın büyük kısmında ekran dışındadır.
    private func halkaGorunur(merkez: CGPoint, yaricap: CGFloat, boyut: CGSize) -> Bool {
        let yakinX = min(max(merkez.x, 0), boyut.width)
        let yakinY = min(max(merkez.y, 0), boyut.height)
        let enYakin = hypot(merkez.x - yakinX, merkez.y - yakinY)
        let enUzak = hypot(max(abs(merkez.x), abs(boyut.width - merkez.x)),
                           max(abs(merkez.y), abs(boyut.height - merkez.y)))
        return yaricap + 6 >= enYakin && yaricap - 6 <= enUzak
    }

    // MARK: - Hareketler

    /// Dokunma: parmak kalkınca sayar. Uzun basış çıkış olduğu için, uzun süren
    /// ya da kayan dokunuşlar saymaz.
    private var dokunmaHareketi: some Gesture {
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
                guard !cikiliyor else { return }
                guard sure < Self.cikisSuresi else { return }
                guard hypot(deger.translation.width, deger.translation.height) < 28 else { return }
                say(deger.location)
            }
    }

    private func zenCik() {
        guard !cikiliyor else { return }
        cikiliyor = true
        basmaBaslangici = nil
        Haptik.paylasilan.secim()
        kapat()
    }

    // MARK: - Sayma

    private func say(_ nokta: CGPoint) {
        let sonuc = depo.artir(zikir)
        if depo.ayarlar.sesAcik { TespihSesi.paylasilan.cal() }

        let guc: Double
        switch sonuc {
        case .normal:
            guc = 1.0
            Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
        case .doruk:
            guc = 1.7
            Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
        case .hedef:
            guc = 2.3
            if depo.ayarlar.hedefteTitresim {
                Haptik.paylasilan.hedefTamamlandi()
            } else {
                Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            }
        }

        dalgaEkle(nokta, guc: guc)
    }

    private func dalgaEkle(_ nokta: CGPoint, guc: Double) {
        dalgalar.append(Dalga(merkez: nokta, dogum: Date(), guc: guc))
        if dalgalar.count > Self.enFazlaDalga {
            dalgalar.removeFirst(dalgalar.count - Self.enFazlaDalga)
        }
        temizlikPlanla()
    }

    /// Sönen dalgaları listeden düşürür. Liste boşalınca `TimelineView`
    /// duraklar; yoksa ekran bir daha dokunulmasa da 60 fps çizmeye devam eder.
    private func temizlikPlanla() {
        temizlikGorevi?.cancel()
        temizlikGorevi = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64((Self.omur + 0.3) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            let simdi = Date()
            dalgalar.removeAll { simdi.timeIntervalSince($0.dogum) > Self.omur }
        }
    }
}

#Preview {
    ZenGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}
