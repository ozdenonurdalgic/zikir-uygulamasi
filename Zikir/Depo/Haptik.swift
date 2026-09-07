import CoreHaptics
import UIKit

/// Titreşim motoru.
///
/// Öncelik **CoreHaptics**tedir: her vuruşun yoğunluğu ve keskinliği ayrı ayrı
/// ayarlanabildiği için "çok hafif → güçlü" aralığı gerçekten hissedilir farkla
/// verilebilir. CoreHaptics bulunmayan cihazlarda (veya motor açılamazsa)
/// `UIFeedbackGenerator` ile yaklaşık karşılıklara düşülür.
@MainActor
final class Haptik {

    static let paylasilan = Haptik()

    private var motor: CHHapticEngine?
    private var motorHazir = false

    private let hafifJenerator  = UIImpactFeedbackGenerator(style: .light)
    private let ortaJenerator   = UIImpactFeedbackGenerator(style: .medium)
    private let gucluJenerator  = UIImpactFeedbackGenerator(style: .heavy)
    private let yumusakJenerator = UIImpactFeedbackGenerator(style: .soft)
    private let bildirimJenerator = UINotificationFeedbackGenerator()
    private let secimJenerator = UISelectionFeedbackGenerator()

    private var donanimDestekliyor: Bool {
        CHHapticEngine.capabilitiesForHardware().supportsHaptics
    }

    private init() {}

    // MARK: - Yaşam döngüsü

    /// Sayaç ekranı açılırken çağrılır. Motoru önceden başlatmak ilk vuruştaki
    /// gecikmeyi ortadan kaldırır.
    func hazirla() {
        hafifJenerator.prepare()
        ortaJenerator.prepare()
        gucluJenerator.prepare()
        yumusakJenerator.prepare()
        bildirimJenerator.prepare()

        guard donanimDestekliyor else { return }

        // Motor zaten çalışıyorsa sadece restart et (autoShutdown'dan dönüş).
        if let mevcut = motor {
            if !motorHazir {
                do {
                    try mevcut.start()
                    motorHazir = true
                } catch {
                    motor = nil
                    motorHazir = false
                }
            }
            return
        }

        do {
            let yeni = try CHHapticEngine()
            yeni.playsHapticsOnly = true
            yeni.isAutoShutdownEnabled = true

            yeni.resetHandler = { [weak self] in
                guard let self else { return }
                Task { @MainActor in
                    self.motorHazir = false
                    try? self.motor?.start()
                    self.motorHazir = true
                }
            }
            yeni.stoppedHandler = { [weak self] sebep in
                Task { @MainActor in
                    guard let self else { return }
                    self.motorHazir = false
                    // AutoShutdown veya sistemin durdurması sonrası yeniden başlat.
                    do {
                        try self.motor?.start()
                        self.motorHazir = true
                    } catch {
                        self.motor = nil
                    }
                }
            }

            try yeni.start()
            motor = yeni
            motorHazir = true
        } catch {
            motor = nil
            motorHazir = false
        }
    }

    /// Ekrandan çıkarken motoru bırakır.
    func durdur() {
        motor?.stop(completionHandler: nil)
        motorHazir = false
    }

    // MARK: - Vuruş

    /// Her zikir vuruşunda hissedilen tekil titreşim.
    func vurus(_ siddet: TitresimSiddeti) {
        guard siddet != .kapali else { return }
        if !calistir(desenTekVurus(yogunluk: siddet.yogunluk, keskinlik: siddet.keskinlik)) {
            yedekVurus(siddet)
        }
    }

    /// Geri sayarken (eksiye giden vuruşlarda) daha donuk bir geri bildirim.
    func geriVurus(_ siddet: TitresimSiddeti) {
        guard siddet != .kapali else { return }
        let yogunluk = max(0.15, siddet.yogunluk * 0.6)
        if !calistir(desenTekVurus(yogunluk: yogunluk, keskinlik: 0.25)) {
            yumusakJenerator.impactOccurred(intensity: CGFloat(yogunluk))
        }
    }

    // MARK: - Doruk

    /// 33'te bir, 100'de bir gibi ara duraklarda çalınan desen.
    func doruk(_ desen: DorukDeseni) {
        switch desen {
        case .kapali:
            return
        case .sistem:
            bildirimJenerator.notificationOccurred(.success)
        case .ciftVurus:
            if !calistir(desenCiftVurus()) { yedekCiftVurus() }
        case .yukselen:
            if !calistir(desenYukselen()) { yedekYukselen() }
        case .dalga:
            if !calistir(desenDalga()) { yedekYukselen() }
        }
    }

    /// Hedefe ulaşıldığında — doruğun doruğu. Desenden bağımsız, belirgin.
    func hedefTamamlandi() {
        if !calistir(desenHedef()) {
            bildirimJenerator.notificationOccurred(.success)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in
                self?.gucluJenerator.impactOccurred(intensity: 1.0)
            }
        }
    }

    /// Sayaç sıfırlandığında.
    func sifirlandi() {
        if !calistir(desenSifirla()) {
            bildirimJenerator.notificationOccurred(.warning)
        }
    }

    /// Ayar değiştirme, sekme geçişi gibi hafif etkileşimler.
    func secim() {
        secimJenerator.selectionChanged()
    }

    // MARK: - Desenler

    private func olay(_ yogunluk: Float, _ keskinlik: Float, _ zaman: TimeInterval) -> CHHapticEvent {
        CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: min(max(yogunluk, 0), 1)),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: min(max(keskinlik, 0), 1))
            ],
            relativeTime: zaman
        )
    }

    private func desenTekVurus(yogunluk: Float, keskinlik: Float) -> [CHHapticEvent] {
        [olay(yogunluk, keskinlik, 0)]
    }

    private func desenCiftVurus() -> [CHHapticEvent] {
        [olay(0.75, 0.75, 0), olay(0.95, 0.85, 0.10)]
    }

    private func desenYukselen() -> [CHHapticEvent] {
        [olay(0.45, 0.4, 0), olay(0.70, 0.6, 0.09), olay(1.0, 0.85, 0.19)]
    }

    private func desenDalga() -> [CHHapticEvent] {
        let surekli = CHHapticEvent(
            eventType: .hapticContinuous,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.75),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2),
                CHHapticEventParameter(parameterID: .attackTime, value: 0.12),
                CHHapticEventParameter(parameterID: .decayTime, value: 0.4),
                CHHapticEventParameter(parameterID: .sustained, value: 1)
            ],
            relativeTime: 0,
            duration: 0.42
        )
        return [surekli, olay(0.9, 0.7, 0.42)]
    }

    private func desenHedef() -> [CHHapticEvent] {
        [
            olay(0.55, 0.5, 0),
            olay(0.75, 0.65, 0.10),
            olay(1.0, 0.9, 0.20),
            CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.85),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.15),
                    CHHapticEventParameter(parameterID: .attackTime, value: 0.05),
                    CHHapticEventParameter(parameterID: .decayTime, value: 0.5)
                ],
                relativeTime: 0.26,
                duration: 0.55
            )
        ]
    }

    private func desenSifirla() -> [CHHapticEvent] {
        [olay(0.9, 0.2, 0), olay(0.45, 0.15, 0.12)]
    }

    // MARK: - Çalıştırma

    /// Deseni çalar. Motor yoksa/başarısızsa `false` döner ve yedeğe düşülür.
    @discardableResult
    private func calistir(_ olaylar: [CHHapticEvent]) -> Bool {
        guard donanimDestekliyor else { return false }
        if motor == nil { hazirla() }
        guard let motor else { return false }

        do {
            if !motorHazir {
                try motor.start()
                motorHazir = true
            }
            let desen = try CHHapticPattern(events: olaylar, parameters: [])
            let calici = try motor.makePlayer(with: desen)
            try calici.start(atTime: CHHapticTimeImmediate)
            return true
        } catch {
            // Motor bozulmuş olabilir — tamamen yeniden oluşturmayı dene.
            self.motor = nil
            motorHazir = false
            hazirla()
            guard let yeniMotor = self.motor, motorHazir else { return false }
            do {
                let desen = try CHHapticPattern(events: olaylar, parameters: [])
                let calici = try yeniMotor.makePlayer(with: desen)
                try calici.start(atTime: CHHapticTimeImmediate)
                return true
            } catch {
                return false
            }
        }
    }

    // MARK: - Yedek (CoreHaptics yoksa)

    private func yedekVurus(_ siddet: TitresimSiddeti) {
        switch siddet {
        case .kapali:   return
        case .cokHafif: yumusakJenerator.impactOccurred(intensity: 0.4)
        case .hafif:    hafifJenerator.impactOccurred()
        case .orta:     ortaJenerator.impactOccurred()
        case .guclu:    gucluJenerator.impactOccurred()
        }
    }

    private func yedekCiftVurus() {
        ortaJenerator.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) { [weak self] in
            self?.gucluJenerator.impactOccurred()
        }
    }

    private func yedekYukselen() {
        hafifJenerator.impactOccurred()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) { [weak self] in
            self?.ortaJenerator.impactOccurred()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.19) { [weak self] in
            self?.gucluJenerator.impactOccurred()
        }
    }
}
