import SwiftUI
import Foundation
import UIKit

// MARK: - Dalga

/// Ekrana dokununca ya da parmak kayarken doğan tek bir su halkası.
private struct Dalga: Identifiable {
    let id = UUID()
    let merkez: CGPoint
    let dogum: Date
    /// Genlik çarpanı. Doruk ve hedef vuruşlarında büyür, izlerde küçüktür.
    let guc: Double
    /// Sürükleme izi mi? İz halkaları daha yavaş, daha kısa ömürlü ve daha
    /// ucuz çizilir; parmağın ardında bir tekne izi bırakırlar.
    let iz: Bool
}

// MARK: - Zen görünümü

/// Zikir ekranının sade hâli.
///
/// Ekranda yalnızca zikrin **Arapçası**, **okunuşu**, **anlamı** ve **kaçıncı
/// çekildiği** durur; başlık çubuğu, sekmeler, düğmeler yoktur. Dokunulan
/// yerden su halkaları yayılır, ekranın kenarına çarpınca geri döner ve sönene
/// kadar devam eder. Çıkmak için ekrana basılı tutulur.
///
/// **Sayma yöntemi dalganın biçimini de belirler.** Dokunma modunda her
/// dokunuş, dokunulan yerden her yöne aynı biçimde açılan tek bir halka
/// üretir. Sürükleme modunda parmak, ardında iz halkaları bırakır: her biri
/// bırakıldığı noktadan büyümeye başladığı için, parmak dalgadan hızlı
/// gittiğinde halkaların ortak zarfı denizden geçen bir teknenin V izini
/// çizer. (Gerçek Kelvin izi de tam olarak böyle oluşur.)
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
    private static let enFazlaDalga = 34
    private static let cikisSuresi: Double = 0.9    // basılı tutunca çıkış

    // Sürükleme izi
    private static let izHizi: Double = 215
    private static let izSonumu: Double = 0.85
    private static let izOmru: Double = 2.4
    private static let izAraligi: CGFloat = 15      // iki iz halkası arası en az mesafe
    private static let izGucu: Double = 0.34

    @State private var dalgalar: [Dalga] = []
    @State private var ekranBoyutu: CGSize = .zero
    @State private var temizlikGorevi: Task<Void, Never>?
    @State private var haptikGorevi: Task<Void, Never>?
    @State private var basmaBaslangici: Date?
    @State private var basmaNoktasi: CGPoint = .zero
    @State private var sonIzNoktasi: CGPoint?
    @State private var suruklemeTabani: CGFloat = 0
    @State private var flickSayildi = false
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
        .background {
            GeometryReader { olcu in
                Color.clear
                    .onAppear { ekranBoyutu = olcu.size }
                    .onChange(of: olcu.size) { _, yeni in ekranBoyutu = yeni }
            }
            .ignoresSafeArea()
        }
        .contentShape(Rectangle())
        .gesture(hareket)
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
            haptikGorevi?.cancel()
            Haptik.paylasilan.dalgaBitir()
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

    // MARK: - Dalgaların çizimi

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
            guard yas >= 0, yas < omur(dalga) else { continue }

            let sonum = exp(-yas / tau(dalga)) * dalga.guc
            guard sonum > 0.02 else { continue }

            // Suya düşen damlanın (izlerde köpüğün) ilk parlaması.
            let parlamaSuresi = dalga.iz ? 0.35 : 0.55
            if yas < parlamaSuresi {
                let kalan = 1 - yas / parlamaSuresi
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

            let yaricap = CGFloat(yas * hiz(dalga))
            let halkaSayisi = dalga.iz ? 1 : 3
            for (kaynak, katsayi) in kaynaklar(dalga.merkez, boyut, koseler: !dalga.iz) {
                halkaCiz(&baglam, merkez: kaynak, yaricap: yaricap, guc: sonum * katsayi,
                         halkaSayisi: halkaSayisi, boyut: boyut, renk: renk)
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

    private func hiz(_ dalga: Dalga) -> Double { dalga.iz ? Self.izHizi : Self.hiz }
    private func omur(_ dalga: Dalga) -> Double { dalga.iz ? Self.izOmru : Self.omur }
    private func tau(_ dalga: Dalga) -> Double { dalga.iz ? Self.izSonumu : Self.sonumTau }

    /// Dalganın gerçek merkezi + kenar (ve istenirse köşe) yansımalarının
    /// aynalanmış merkezleri. Her biri (nokta, güç katsayısı) çifti olarak döner.
    private func kaynaklar(_ p: CGPoint, _ boyut: CGSize, koseler: Bool) -> [(CGPoint, Double)] {
        let ke = Self.kenarYansimasi
        let ko = Self.koseYansimasi
        let solX = -p.x
        let sagX = 2 * boyut.width - p.x
        let ustY = -p.y
        let altY = 2 * boyut.height - p.y

        var liste: [(CGPoint, Double)] = [
            (p, 1.0),
            (CGPoint(x: solX, y: p.y),  ke),
            (CGPoint(x: sagX, y: p.y),  ke),
            (CGPoint(x: p.x,  y: ustY), ke),
            (CGPoint(x: p.x,  y: altY), ke)
        ]
        if koseler {
            liste.append(contentsOf: [
                (CGPoint(x: solX, y: ustY), ko),
                (CGPoint(x: sagX, y: ustY), ko),
                (CGPoint(x: solX, y: altY), ko),
                (CGPoint(x: sagX, y: altY), ko)
            ])
        }
        return liste
    }

    /// Bir kaynağın peş peşe gelen halkalarını çizer.
    private func halkaCiz(_ baglam: inout GraphicsContext, merkez: CGPoint, yaricap: CGFloat,
                          guc: Double, halkaSayisi: Int, boyut: CGSize, renk: Color) {
        guard guc > 0.02 else { return }

        for i in 0..<halkaSayisi {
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

    /// Tek bir sürükleme hareketi hem dokunmayı hem kaydırmayı karşılar.
    /// Dokunma modunda parmak kalkınca sayılır; sürükleme modunda parmak
    /// kayarken hem iz bırakılır hem de eşiği geçtikçe sayılır. Uzun basış
    /// çıkış olduğu için uzun süren ya da kayan dokunuşlar saymaz.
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

    /// Parmağın ardında bırakılan iz halkaları. Aralarında en az `izAraligi`
    /// punto olur; parmak dalgadan hızlı gidince halkaların ortak zarfı
    /// teknenin V izini çizer.
    private func izBirak(_ nokta: CGPoint) {
        let onceki = sonIzNoktasi ?? nokta
        guard hypot(nokta.x - onceki.x, nokta.y - onceki.y) >= Self.izAraligi else { return }
        sonIzNoktasi = nokta
        dalgaEkle(nokta, guc: Self.izGucu, iz: true)
    }

    /// Sayaç ekranındakiyle aynı kaydırma kuralları: tek hamle bir sayar,
    /// "çoklu sayım" açıksa parmak kalkmadan da her eşikte bir sayar.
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

        dalgaEkle(nokta, guc: guc, iz: false)
    }

    private func geri(_ nokta: CGPoint) {
        guard depo.azalt(zikir) else { return }
        if depo.ayarlar.sesAcik { TespihSesi.paylasilan.cal() }
        if depo.ayarlar.geriSayimTitresimi {
            Haptik.paylasilan.geriVurus(depo.ayarlar.vurusTitresimi)
        }
        dalgaEkle(nokta, guc: 0.7, iz: false)
    }

    private func dalgaEkle(_ nokta: CGPoint, guc: Double, iz: Bool) {
        dalgalar.append(Dalga(merkez: nokta, dogum: Date(), guc: guc, iz: iz))
        if dalgalar.count > Self.enFazlaDalga {
            dalgalar.removeFirst(dalgalar.count - Self.enFazlaDalga)
        }
        temizlikPlanla()
        haptikDonguBaslat()
    }

    /// Sönen dalgaları listeden düşürür. Liste boşalınca `TimelineView`
    /// duraklar; yoksa ekran bir daha dokunulmasa da 60 fps çizmeye devam eder.
    private func temizlikPlanla() {
        temizlikGorevi?.cancel()
        temizlikGorevi = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64((Self.omur + 0.3) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            let simdi = Date()
            dalgalar.removeAll { simdi.timeIntervalSince($0.dogum) > omur($0) }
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
                let an = Date()
                Haptik.paylasilan.dalgaSeviyesi(dalgaTitresimSeviyesi(an))
                let canliVar = dalgalar.contains { an.timeIntervalSince($0.dogum) < omur($0) }
                if !canliVar { break }
                try? await Task.sleep(nanoseconds: 40_000_000)
            }
        }
    }

    /// O anki titreşim şiddeti (0…1). İki bileşenin toplamıdır:
    ///
    /// - **Zemin uğultusu:** yaşayan dalgaların toplam enerjisi. Su canlıyken
    ///   elde hafif bir varlık hissi bırakır, dalga söndükçe o da söner.
    /// - **Çarpma kabarmaları:** bir dalganın önü ekranın kenarına vardığında
    ///   (yarıçap, merkezin o kenara uzaklığına eşitlendiğinde) kısa bir
    ///   kabarma. Dalga dört kenara sırayla çarptıkça birbiri ardına gelen
    ///   yumuşak tokatlar hissedilir; her turda daha zayıf.
    ///
    /// Sonuç, kullanıcının vuruş şiddeti tercihiyle ölçeklenir ve zen modunun
    /// sakinliğini bozmayacak bir tavanın altında tutulur.
    private func dalgaTitresimSeviyesi(_ an: Date) -> Double {
        guard ekranBoyutu.width > 1, ekranBoyutu.height > 1 else { return 0 }

        var zemin = 0.0
        var carpma = 0.0

        for dalga in dalgalar {
            let yas = an.timeIntervalSince(dalga.dogum)
            guard yas >= 0, yas < omur(dalga) else { continue }

            let enerji = exp(-yas / tau(dalga)) * dalga.guc * (dalga.iz ? 0.22 : 1)
            guard enerji > 0.01 else { continue }
            zemin += enerji

            let yaricap = yas * hiz(dalga)
            for uzaklik in kenarUzakliklari(dalga.merkez, ekranBoyutu) {
                let fark = (yaricap - uzaklik) / 70      // ~70 punto genişliğinde kabarma
                guard abs(fark) < 2.5 else { continue }
                carpma += enerji * exp(-fark * fark)
            }
        }

        let seviye = min(1, zemin * 0.10) + min(1, carpma * 0.34)
        let carpan = Double(depo.ayarlar.vurusTitresimi.yogunluk)
        return min(0.55, seviye) * carpan
    }

    /// Dalganın kenarlara varana kadar kat ettiği yollar: önce dört kenar,
    /// sonra yansıyıp karşı kenara ulaştığı ikinci tur.
    private func kenarUzakliklari(_ p: CGPoint, _ boyut: CGSize) -> [Double] {
        let sol = Double(p.x)
        let sag = Double(boyut.width - p.x)
        let ust = Double(p.y)
        let alt = Double(boyut.height - p.y)
        let genislik = Double(boyut.width)
        let yukseklik = Double(boyut.height)

        return [
            sol, sag, ust, alt,
            genislik + sol, 2 * genislik - sol,
            yukseklik + ust, 2 * yukseklik - ust
        ]
    }
}

#Preview {
    ZenGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}
