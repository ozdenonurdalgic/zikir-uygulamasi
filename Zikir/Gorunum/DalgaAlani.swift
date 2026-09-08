import SwiftUI

// MARK: - Dalga

/// Bir dokunuşta ya da bir vuruşta doğan tek su halkası.
struct Dalga: Identifiable {
    let id = UUID()
    let merkez: CGPoint
    let dogum: Date
    /// Genlik çarpanı. Doruk ve hedef vuruşlarında büyür, izlerde küçüktür.
    let guc: Double
    /// Sürükleme izi mi? İz halkaları daha yavaş, daha kısa ömürlü ve daha
    /// ucuz çizilir; parmağın ardında tekne izi bırakırlar.
    let iz: Bool
}

// MARK: - Dalga motoru

/// Dalgaları tutan, söneni düşüren ve o anki titreşim şiddetini hesaplayan
/// motor. Zen ekranı da otomatik zikir ekranı da bunu kullanır.
@MainActor
final class DalgaMotoru: ObservableObject {

    static let hiz: Double = 330            // punto / saniye
    static let sonumTau: Double = 1.8       // sönüm zaman sabiti (saniye)
    static let omur: Double = 5.5           // bir dalganın ömrü
    static let halkaAraligi: CGFloat = 26   // peş peşe gelen halkaların arası
    static let kenarYansimasi: Double = 0.60
    static let koseYansimasi: Double = 0.36
    static let enFazlaDalga = 34

    static let izHizi: Double = 215
    static let izSonumu: Double = 0.85
    static let izOmru: Double = 2.4
    static let izGucu: Double = 0.34

    @Published private(set) var dalgalar: [Dalga] = []

    /// Kenar yansımalarının hesaplanabilmesi için ekranın ölçüsü.
    var ekranBoyutu: CGSize = .zero

    private var temizlikGorevi: Task<Void, Never>?

    // MARK: Dalga başına ölçüler

    static func hiz(_ dalga: Dalga) -> Double { dalga.iz ? izHizi : hiz }
    static func omur(_ dalga: Dalga) -> Double { dalga.iz ? izOmru : omur }
    static func tau(_ dalga: Dalga) -> Double { dalga.iz ? izSonumu : sonumTau }

    // MARK: Ekleme ve temizlik

    func ekle(_ nokta: CGPoint, guc: Double, iz: Bool = false) {
        dalgalar.append(Dalga(merkez: nokta, dogum: Date(), guc: guc, iz: iz))
        if dalgalar.count > Self.enFazlaDalga {
            dalgalar.removeFirst(dalgalar.count - Self.enFazlaDalga)
        }
        temizlikPlanla()
    }

    /// Ekranın ortasından dalga başlatır — otomatik zikirde vuruşlar buradan doğar.
    func merkezdenEkle(guc: Double) {
        guard ekranBoyutu.width > 1 else { return }
        ekle(CGPoint(x: ekranBoyutu.width / 2, y: ekranBoyutu.height / 2), guc: guc)
    }

    func bosalt() {
        temizlikGorevi?.cancel()
        temizlikGorevi = nil
        dalgalar.removeAll()
    }

    var canliVar: Bool {
        let simdi = Date()
        return dalgalar.contains { simdi.timeIntervalSince($0.dogum) < Self.omur($0) }
    }

    /// Sönen dalgaları listeden düşürür. Liste boşalınca çizim duraklar; yoksa
    /// ekran bir daha dokunulmasa da 60 fps çizmeye devam eder.
    private func temizlikPlanla() {
        temizlikGorevi?.cancel()
        temizlikGorevi = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64((Self.omur + 0.3) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            let simdi = Date()
            dalgalar.removeAll { simdi.timeIntervalSince($0.dogum) > Self.omur($0) }
        }
    }

    // MARK: Titreşim

    /// O anki titreşim şiddeti (0…1). İki bileşenin toplamıdır:
    ///
    /// - **Zemin uğultusu:** yaşayan dalgaların toplam enerjisi.
    /// - **Çarpma kabarmaları:** bir dalganın önü ekranın kenarına vardığında
    ///   (yarıçap, merkezin o kenara uzaklığına eşitlendiğinde) kısa bir
    ///   kabarma. Dalga kenarlara sırayla çarptıkça yumuşak tokatlar
    ///   hissedilir; her turda daha zayıf.
    func titresimSeviyesi(_ an: Date) -> Double {
        guard ekranBoyutu.width > 1, ekranBoyutu.height > 1 else { return 0 }

        var zemin = 0.0
        var carpma = 0.0

        for dalga in dalgalar {
            let yas = an.timeIntervalSince(dalga.dogum)
            guard yas >= 0, yas < Self.omur(dalga) else { continue }

            let enerji = exp(-yas / Self.tau(dalga)) * dalga.guc * (dalga.iz ? 0.22 : 1)
            guard enerji > 0.01 else { continue }
            zemin += enerji

            let yaricap = yas * Self.hiz(dalga)
            for uzaklik in kenarUzakliklari(dalga.merkez) {
                let fark = (yaricap - uzaklik) / 70      // ~70 punto genişliğinde kabarma
                guard abs(fark) < 2.5 else { continue }
                carpma += enerji * exp(-fark * fark)
            }
        }

        return min(0.55, min(1, zemin * 0.10) + min(1, carpma * 0.34))
    }

    /// Dalganın kenarlara varana kadar kat ettiği yollar: önce dört kenar,
    /// sonra yansıyıp karşı kenara ulaştığı ikinci tur.
    private func kenarUzakliklari(_ p: CGPoint) -> [Double] {
        let sol = Double(p.x)
        let sag = Double(ekranBoyutu.width - p.x)
        let ust = Double(p.y)
        let alt = Double(ekranBoyutu.height - p.y)
        let genislik = Double(ekranBoyutu.width)
        let yukseklik = Double(ekranBoyutu.height)

        return [
            sol, sag, ust, alt,
            genislik + sol, 2 * genislik - sol,
            yukseklik + ust, 2 * yukseklik - ust
        ]
    }
}

// MARK: - Çizim

/// Dalgaları çizen katman.
///
/// **Yansıma nasıl çiziliyor:** dalga denklemi çözülmüyor; "görüntü kaynağı"
/// (method of images) yöntemi kullanılıyor. Bir dalganın kenardan yansıması,
/// kenarın öteki tarafındaki aynalanmış bir noktadan aynı anda çıkmış dalgayla
/// birebir aynıdır. Dört kenar + dört köşe için aynalanmış merkezler aynı
/// yarıçapla, azaltılmış genlikle çizilince yansıma bedavaya gelir. Ekranı
/// kesmeyen halkalar hiç çizilmez.
struct DalgaAlani: View {
    @ObservedObject var motor: DalgaMotoru
    var renk: Color

    var body: some View {
        TimelineView(.animation(paused: motor.dalgalar.isEmpty)) { zaman in
            Canvas { baglam, boyut in
                cizim(&baglam, boyut: boyut, an: zaman.date)
            }
        }
    }

    private func cizim(_ baglam: inout GraphicsContext, boyut: CGSize, an: Date) {
        for dalga in motor.dalgalar {
            let yas = an.timeIntervalSince(dalga.dogum)
            guard yas >= 0, yas < DalgaMotoru.omur(dalga) else { continue }

            let sonum = exp(-yas / DalgaMotoru.tau(dalga)) * dalga.guc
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

            let yaricap = CGFloat(yas * DalgaMotoru.hiz(dalga))
            let halkaSayisi = dalga.iz ? 1 : 3
            for (kaynak, katsayi) in kaynaklar(dalga.merkez, boyut, koseler: !dalga.iz) {
                halkaCiz(&baglam, merkez: kaynak, yaricap: yaricap, guc: sonum * katsayi,
                         halkaSayisi: halkaSayisi, boyut: boyut)
            }
        }
    }

    /// Dalganın gerçek merkezi + kenar (ve istenirse köşe) yansımalarının
    /// aynalanmış merkezleri.
    private func kaynaklar(_ p: CGPoint, _ boyut: CGSize, koseler: Bool) -> [(CGPoint, Double)] {
        let ke = DalgaMotoru.kenarYansimasi
        let ko = DalgaMotoru.koseYansimasi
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

    private func halkaCiz(_ baglam: inout GraphicsContext, merkez: CGPoint, yaricap: CGFloat,
                          guc: Double, halkaSayisi: Int, boyut: CGSize) {
        guard guc > 0.02 else { return }

        for i in 0..<halkaSayisi {
            let r = yaricap - CGFloat(i) * DalgaMotoru.halkaAraligi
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
}
