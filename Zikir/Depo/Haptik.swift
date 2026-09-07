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
                    self.motoruBaslat()
                }
            }
            yeni.stoppedHandler = { [weak self] sebep in
                Task { @MainActor in
                    guard let self else { return }
                    self.motorCalisiyor = false
                    self.calicilar.removeAll()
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
        motor?.stop(completionHandler: nil)
        motorCalisiyor = false
        calicilar.removeAll()
    }

    // MARK: - Vuruş

    /// Her zikir vuruşunda hissedilen titreşim.
    func vurus(_ siddet: TitresimSiddeti) {
        guard siddet != .kapali else { return }
        if !cal("vurus-\(siddet.rawValue)", vurusOlaylari(siddet)) {
            yedekVurus(siddet)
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

    /// Tek vuruş: keskin ilk darbe + (üst kademelerde) kısa gövde.
    private func vurusOlaylari(_ siddet: TitresimSiddeti) -> [CHHapticEvent] {
        var olaylar = [gecici(siddet.yogunluk, siddet.keskinlik, 0)]
        if siddet.govdeSuresi > 0 {
            olaylar.append(
                surekli(
                    siddet.yogunluk * 0.9,
                    max(0.02, siddet.keskinlik * 0.5),
                    0.006,
                    siddet.govdeSuresi,
                    cikis: Float(siddet.govdeSuresi)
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
