import CoreHaptics
import UIKit

/// Titreşim motoru.
///
/// Tasarım notları — ilk sürümdeki üç hata buradan giderildi:
///
/// 1. **Çalıcı tutulmuyordu.** `makePlayer` ile üretilen `CHHapticPatternPlayer`
///    yerel değişkende duruyordu; `start` çağrısından hemen sonra ARC onu serbest
///    bırakınca titreşim ya hiç çalmıyor ya da yarıda kesiliyordu. Artık çalıcılar
///    profil başına bir kez üretilip `calicilar` sözlüğünde tutuluyor.
///
/// 2. **Durmuş motor yeniden başlatılmıyordu.** `hazirla()` "motor zaten var" deyip
///    erken dönüyordu; oysa iOS motoru arka plana geçince ya da boşta kalınca
///    durduruyor. Ayarlar ekranına gidip dönünce titreşimin susmasının sebebi
///    buydu. Artık her `hazirla()` motoru çalışır hâle getiriyor.
///
/// 3. **Şiddet arttıkça keskinlik de artıyordu.** CoreHaptics'te keskinlik yüksek
///    olunca vuruş inceliyor; "güçlü" ayarı bu yüzden ağır değil cırlak
///    hissettiriyordu. Artık yoğunluk yükselirken keskinlik düşüyor ve en üst iki
///    kademeye kısa bir sürekli "gövde" ekleniyor — ağırlığı veren şey bu.
@MainActor
final class Haptik: ObservableObject {

    static let paylasilan = Haptik()

    // MARK: - Durum (ayarlar ekranındaki tanılama satırı)

    enum Durum: Equatable {
        case coreHaptics      // tam yetenek
        case yedek            // CoreHaptics yok, UIKit geri bildirimi
        case desteklenmiyor   // cihaz titreşimi hiç desteklemiyor

        var metin: String {
            switch self {
            case .coreHaptics:    return "CoreHaptics etkin — tam çözünürlüklü titreşim"
            case .yedek:          return "Yedek mod — standart iOS geri bildirimi"
            case .desteklenmiyor: return "Bu cihaz dokunsal geri bildirimi desteklemiyor"
            }
        }

        var simge: String {
            switch self {
            case .coreHaptics:    return "checkmark.circle.fill"
            case .yedek:          return "exclamationmark.triangle.fill"
            case .desteklenmiyor: return "xmark.circle.fill"
            }
        }
    }

    @Published private(set) var durum: Durum = .yedek
    @Published private(set) var sonHata: String?

    // MARK: - İç durum

    private var motor: CHHapticEngine?
    private var motorCalisiyor = false

    /// Profil başına üretilmiş, **tutulan** çalıcılar. Tutulmazsa titreşim kesilir.
    private var calicilar: [String: CHHapticPatternPlayer] = [:]

    /// Zen modundaki dalgalar için sürekli çalan tek titreşim (bkz. `dalgaBasla`).
    private var dalgaCalici: CHHapticAdvancedPatternPlayer?
    private var dalgaCaliyor = false

    private let yumusak  = UIImpactFeedbackGenerator(style: .soft)
    private let hafifJen = UIImpactFeedbackGenerator(style: .light)
    private let ortaJen  = UIImpactFeedbackGenerator(style: .medium)
    private let agirJen  = UIImpactFeedbackGenerator(style: .heavy)
    private let katiJen  = UIImpactFeedbackGenerator(style: .rigid)
    private let bildirim = UINotificationFeedbackGenerator()
    private let secimJen = UISelectionFeedbackGenerator()

    private var donanimVar: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    private init() {
        durum = donanimVar ? .coreHaptics : .yedek
    }

    // MARK: - Yaşam döngüsü

    /// Sayaç ekranı açılırken, uygulama öne gelirken ve ayarlar ekranında çağrılır.
    /// Motor durmuşsa yeniden başlatır — erken dönmez.
    func hazirla() {
        #if DEBUG
        let olcumBaslangici = CFAbsoluteTimeGetCurrent()
        defer { sureyiYaz("Haptik.hazirla", olcumBaslangici) }
        #endif
        yumusak.prepare()
        hafifJen.prepare()
        ortaJen.prepare()
        agirJen.prepare()
        katiJen.prepare()
        bildirim.prepare()

        guard donanimVar else {
            durum = .yedek
            return
        }

        if motor == nil { motorKur() }
        motoruBaslat()
    }

    private func motorKur() {
        do {
            let yeni = try CHHapticEngine()
            yeni.playsHapticsOnly = true
            // Otomatik kapanma açık olursa motor sessizce durur ve bir sonraki
            // vuruş kaybolur; yaşam döngüsünü kendimiz yönetiyoruz.
            yeni.isAutoShutdownEnabled = false

            yeni.resetHandler = { [weak self] in
                Task { @MainActor in
                    guard let self else { return }
                    self.motorCalisiyor = false
                    self.calicilar.removeAll()   // çalıcılar motora bağlıdır
                    self.dalgaCalici = nil
                    self.dalgaCaliyor = false
                    self.motoruBaslat()
                }
            }
            yeni.stoppedHandler = { [weak self] sebep in
                Task { @MainActor in
                    guard let self else { return }
                    self.motorCalisiyor = false
                    self.calicilar.removeAll()
                    self.dalgaCalici = nil
                    self.dalgaCaliyor = false
                    self.sonHata = "Motor durdu (\(sebep.rawValue))"
                }
            }

            motor = yeni
            durum = .coreHaptics
        } catch {
            motor = nil
            durum = .yedek
            sonHata = error.localizedDescription
        }
    }

    private func motoruBaslat() {
        guard let motor, !motorCalisiyor else { return }
        do {
            try motor.start()
            motorCalisiyor = true
            durum = .coreHaptics
            sonHata = nil
        } catch {
            motorCalisiyor = false
            durum = .yedek
            sonHata = error.localizedDescription
        }
    }

    /// Uygulama arka plana geçerken.
    func duraklat() {
        dalgaBitir()
        motor?.stop(completionHandler: nil)
        motorCalisiyor = false
        calicilar.removeAll()
        dalgaCalici = nil
    }

    // MARK: - Dalga titreşimi (sürekli)

    /// Zen modundaki dalgalar için sürekli çalan, şiddeti dışarıdan anlık
    /// ayarlanan tek bir titreşim.
    ///
    /// Vuruşlar gibi hazır desen çalmak burada işe yaramaz: dalga saniyelerce
    /// sürer, kenarlara çarpar ve sönerken şiddeti sürekli değişir.
    /// CoreHaptics'te bunun yolu, uzun süreli (döngüye alınmış) bir
    /// `hapticContinuous` olayı başlatıp yoğunluğunu **çalarken**
    /// `hapticIntensityControl` dinamik parametresiyle sürmektir. Böylece tek
    /// bir titreşim, dalganın enerjisiyle birlikte kabarır ve söner.
    ///
    /// Sessizden başlar; `dalgaSeviyesi` ile beslenmezse hiçbir şey hissedilmez.
    func dalgaBasla() {
        guard donanimVar, !dalgaCaliyor else { return }
        if motor == nil { motorKur() }
        if !motorCalisiyor { motoruBaslat() }
        guard motorCalisiyor, let motor else { return }

        do {
            if dalgaCalici == nil {
                let olay = CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: [
                        CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                        CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.12),
                        CHHapticEventParameter(parameterID: .attackTime, value: 0),
                        CHHapticEventParameter(parameterID: .sustained, value: 1)
                    ],
                    relativeTime: 0,
                    duration: 4
                )
                let desen = try CHHapticPattern(events: [olay], parameters: [])
                let calici = try motor.makeAdvancedPlayer(with: desen)
                calici.loopEnabled = true          // dalga 4 saniyeden uzun yaşayabilir
                dalgaCalici = calici
            }
            guard let dalgaCalici else { return }
            try dalgaCalici.sendParameters([siddetParametresi(0)], atTime: CHHapticTimeImmediate)
            try dalgaCalici.start(atTime: CHHapticTimeImmediate)
            dalgaCaliyor = true
        } catch {
            sonHata = error.localizedDescription
            dalgaCalici = nil
            dalgaCaliyor = false
        }
    }

    /// Anlık şiddet (0…1). Zen ekranı bunu saniyede ~25 kez günceller.
    func dalgaSeviyesi(_ seviye: Double) {
        guard dalgaCaliyor, let dalgaCalici else { return }
        try? dalgaCalici.sendParameters(
            [siddetParametresi(Float(min(1, max(0, seviye))))],
            atTime: CHHapticTimeImmediate
        )
    }

    /// Sürekli titreşimi durdurur. Dalga sönünce çağrılır; unutulursa motor
    /// boş yere açık kalır.
    func dalgaBitir() {
        guard dalgaCaliyor else { return }
        dalgaCaliyor = false
        try? dalgaCalici?.stop(atTime: CHHapticTimeImmediate)
    }

    private func siddetParametresi(_ deger: Float) -> CHHapticDynamicParameter {
        CHHapticDynamicParameter(parameterID: .hapticIntensityControl, value: deger, relativeTime: 0)
    }

    // MARK: - Vuruş

    /// Her zikir vuruşunda hissedilen titreşim.
    func vurus(_ siddet: TitresimSiddeti) {
        guard siddet != .kapali else { return }
        if !cal("vurus-\(siddet.rawValue)", vurusOlaylari(siddet)) {
            yedekVurus(siddet)
            return
        }
        // Üst kademelerde iOS'un kendi darbesi desenin üstüne biner: motor iki
        // ayrı yoldan sürülünce vuruş belirgin biçimde toklaşır. Donanımın da
        // bir tavanı var; bunun ötesine geçilemez.
        if siddet.sistemDarbesiEkle {
            agirJen.impactOccurred(intensity: 1.0)
        }
    }

    /// Geri sayarken — aynı şiddetin daha donuk, yumuşak hâli.
    func geriVurus(_ siddet: TitresimSiddeti) {
        guard siddet != .kapali else { return }
        let olaylar = [gecici(max(0.18, siddet.yogunluk * 0.55), 0.18, 0)]
        if !cal("geri-\(siddet.rawValue)", olaylar) {
            yumusak.impactOccurred(intensity: CGFloat(max(0.3, siddet.yogunluk * 0.55)))
        }
    }

    // MARK: - Doruk

    func doruk(_ desen: DorukDeseni) {
        switch desen {
        case .kapali:
            return
        case .sistem:
            bildirim.notificationOccurred(.success)
        case .ciftVurus:
            if !cal("doruk-cift", [gecici(0.85, 0.55, 0), gecici(1.0, 0.35, 0.10)]) { yedekCift() }
        case .yukselen:
            if !cal("doruk-yukselen", [gecici(0.5, 0.6, 0), gecici(0.75, 0.42, 0.09), gecici(1.0, 0.22, 0.19)]) { yedekYukselen() }
        case .dalga:
            if !cal("doruk-dalga", dalgaOlaylari()) { yedekYukselen() }
        case .cekic:
            if !cal("doruk-cekic", cekicOlaylari()) { yedekCekic() }
        }
    }

    /// Hedefe ulaşıldığında — desenden bağımsız, en belirgin geri bildirim.
    func hedefTamamlandi() {
        if !cal("hedef", hedefOlaylari()) {
            bildirim.notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in
                self?.agirJen.impactOccurred(intensity: 1.0)
            }
        }
    }

    func sifirlandi() {
        if !cal("sifirla", [gecici(0.9, 0.15, 0), gecici(0.45, 0.1, 0.12)]) {
            bildirim.notificationOccurred(.warning)
        }
    }

    func secim() {
        secimJen.selectionChanged()
    }

    /// Ayarlar ekranındaki canlı önizleme.
    func onizle(_ siddet: TitresimSiddeti) {
        hazirla()
        vurus(siddet)
    }

    // MARK: - Desenler

    private func gecici(_ yogunluk: Float, _ keskinlik: Float, _ zaman: TimeInterval) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: kirp(yogunluk)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: kirp(keskinlik))
            ],
            relativeTime: zaman
        )
    }

    private func surekli(_ yogunluk: Float, _ keskinlik: Float, _ zaman: TimeInterval, _ sure: TimeInterval, cikis: Float = 0.1) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: kirp(yogunluk)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: kirp(keskinlik)),
                CHHapticEventParameter(parameterID: .attackTime, value: 0),
                CHHapticEventParameter(parameterID: .decayTime, value: cikis),
                CHHapticEventParameter(parameterID: .sustained, value: 1)
            ],
            relativeTime: zaman,
            duration: sure
        )
    }

    private func kirp(_ deger: Float) -> Float { min(max(deger, 0), 1) }

    /// Tek vuruş: ana darbe + gövde + pekiştirme darbeleri.
    ///
    /// Yoğunluğun tavanı 1.0'dır; "daha güçlü" bir vuruş tek bir olaydan
    /// çıkarılamaz. Ağırlık üç yerden gelir: (1) keskinliği düşürmek —
    /// vuruşu inceltmeden derinleştirir, (2) darbenin ardına kısa bir sürekli
    /// gövde eklemek, (3) motoru birkaç on milisaniye arayla yeniden sürmek.
    /// Üst kademeler üçünü birden kullanır; el bunu tek ama ağır bir vuruş
    /// olarak hisseder.
    private func vurusOlaylari(_ siddet: TitresimSiddeti) -> [CHHapticEvent] {
        var olaylar = [gecici(siddet.yogunluk, siddet.keskinlik, 0)]

        if siddet.govdeSuresi > 0 {
            olaylar.append(
                surekli(
                    siddet.yogunluk,
                    max(0.02, siddet.keskinlik * 0.5),
                    0.004,
                    siddet.govdeSuresi,
                    cikis: Float(siddet.govdeSuresi)
                )
            )
            // İkinci gövde katmanı: çakışan olaylar toplandığı için motor daha
            // sert sürülür. Keskinliği biraz farklı verilir ki tek bir olayın
            // kopyası gibi değil, kalınlaşmış bir gövde gibi hissedilsin.
            if siddet.ciftGovde {
                olaylar.append(
                    surekli(
                        siddet.yogunluk,
                        max(0.02, siddet.keskinlik * 0.5 + 0.10),
                        0.010,
                        siddet.govdeSuresi * 0.85,
                        cikis: Float(siddet.govdeSuresi * 0.85)
                    )
                )
            }
        }

        // Pekiştirme darbeleri sıklaştıkça vuruş tek ve ağır bir darbe gibi
        // hissedilir; aralık büyürse ayrı ayrı tıklar duyulmaya başlar.
        for i in 0..<siddet.pekistirme {
            let zaman = 0.020 + Double(i) * 0.020
            olaylar.append(
                gecici(
                    siddet.yogunluk * (1 - Float(i) * 0.06),
                    max(0.02, siddet.keskinlik * 0.9),
                    zaman
                )
            )
        }

        return olaylar
    }

    private func dalgaOlaylari() -> [CHHapticEvent] {
        [surekli(0.8, 0.18, 0, 0.42, cikis: 0.4), gecici(0.95, 0.5, 0.42)]
    }

    private func cekicOlaylari() -> [CHHapticEvent] {
        [gecici(1.0, 0.05, 0), surekli(1.0, 0.03, 0.005, 0.16, cikis: 0.16)]
    }

    private func hedefOlaylari() -> [CHHapticEvent] {
        [
            gecici(0.6, 0.55, 0),
            gecici(0.8, 0.38, 0.10),
            gecici(1.0, 0.18, 0.20),
            surekli(0.9, 0.08, 0.26, 0.55, cikis: 0.5)
        ]
    }

    // MARK: - Çalıştırma

    /// Deseni çalar. Çalıcı bir kez üretilip tutulur; motor durmuşsa yeniden başlatılır.
    /// Başaramazsa `false` döner ve çağıran yedeğe düşer.
    @discardableResult
    private func cal(_ anahtar: String, _ olaylar: [CHHapticEvent]) -> Bool {
        guard donanimVar else { return false }
        if motor == nil { motorKur() }
        guard motor != nil else { return false }
        if !motorCalisiyor { motoruBaslat() }
        guard motorCalisiyor else { return false }

        if calistirmayiDene(anahtar, olaylar) { return true }

        // Çalıcı motorla birlikte geçersizleşmiş olabilir: bir kez sıfırdan dene.
        calicilar.removeValue(forKey: anahtar)
        motorCalisiyor = false
        motoruBaslat()
        guard motorCalisiyor else { return false }
        return calistirmayiDene(anahtar, olaylar)
    }

    private func calistirmayiDene(_ anahtar: String, _ olaylar: [CHHapticEvent]) -> Bool {
        do {
            let calici: CHHapticPatternPlayer
            if let mevcut = calicilar[anahtar] {
                calici = mevcut
            } else {
                guard let motor else { return false }
                let desen = try CHHapticPattern(events: olaylar, parameters: [])
                calici = try motor.makePlayer(with: desen)
                calicilar[anahtar] = calici          // <-- tutuluyor
            }
            try calici.start(atTime: CHHapticTimeImmediate)
            return true
        } catch {
            sonHata = error.localizedDescription
            return false
        }
    }

    // MARK: - Yedek (CoreHaptics yoksa)

    private func yedekVurus(_ siddet: TitresimSiddeti) {
        switch siddet {
        case .kapali:   return
        case .cokHafif: yumusak.impactOccurred(intensity: 0.45)
        case .hafif:    hafifJen.impactOccurred()
        case .orta:     ortaJen.impactOccurred()
        case .guclu:    agirJen.impactOccurred()
        case .agir:
            agirJen.impactOccurred(intensity: 1.0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.035) { [weak self] in
                self?.katiJen.impactOccurred(intensity: 0.9)
            }
        case .sarsici:
            agirJen.impactOccurred(intensity: 1.0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.030) { [weak self] in
                self?.agirJen.impactOccurred(intensity: 1.0)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.070) { [weak self] in
                self?.katiJen.impactOccurred(intensity: 0.95)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.110) { [weak self] in
                self?.agirJen.impactOccurred(intensity: 0.85)
            }
        }
    }

    private func yedekCift() {
        ortaJen.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) { [weak self] in
            self?.agirJen.impactOccurred()
        }
    }

    private func yedekYukselen() {
        hafifJen.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) { [weak self] in
            self?.ortaJen.impactOccurred()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.19) { [weak self] in
            self?.agirJen.impactOccurred()
        }
    }

    private func yedekCekic() {
        agirJen.impactOccurred(intensity: 1.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.03) { [weak self] in
            self?.agirJen.impactOccurred(intensity: 0.7)
        }
    }
}
