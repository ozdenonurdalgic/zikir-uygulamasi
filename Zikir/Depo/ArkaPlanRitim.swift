import AVFoundation
import MediaPlayer
import UIKit

/// Metronomun arka planda (telefon kilitliyken, başka uygulamadayken) sürmesi.
///
/// ## Nasıl
///
/// iOS arka plandaki bir uygulamayı ancak **ses çalıyorsa** uyanık tutar
/// (`UIBackgroundModes = audio`, bkz. `Info.plist`). Metronomun vuruşları kısa
/// ve aralıklı; aradaki sessizlikte sistem uygulamayı askıya alırdı. Bu yüzden
/// ritim çalarken arkada **sessiz bir döngü** (sıfırlarla dolu bir tampon)
/// kesintisiz çalınıyor: duyulmuyor ama sistem uygulamayı "ses çalıyor" sayıyor
/// ve ritmin zamanlayıcısı işlemeye devam ediyor.
///
/// Oturum bu süre boyunca `.playback`: `.ambient` arka planda susturulur ve
/// sessiz tuşuna uyar. Bedeli, metronom çalarken telefon sessizde de olsa
/// sesin duyulması — metronomu sesli kullanan için istenen de bu. Oturum
/// başka uygulamalarla karışmıyor (`mixWithOthers` yok), çünkü ancak böyle
/// kilit ekranında "şu an çalan" olarak görünüp oradan durdurulabiliyor.
///
/// ## Sınır
///
/// Arka planda **titreşim çalmaz**: iOS arka plandaki uygulamaya dokunsal
/// motoru vermiyor. Bu yüzden arka plan yalnızca metronomun sesi açıkken
/// devreye giriyor; ses kapalıysa ritim eskisi gibi arka plana geçince durur.
@MainActor
final class ArkaPlanRitim {

    static let paylasilan = ArkaPlanRitim()

    /// Kilit ekranından başlat / durdur istekleri. Metronom ekranı bağlar.
    var baslatIstegi: (() -> Void)?
    var durdurIstegi: (() -> Void)?

    /// Oturum `.playback` ve kilit ekranı kontrolleri kurulu mu.
    private(set) var acik = false
    /// Sessiz döngü çalıyor mu — arka planda ritmin sürmesi buna bağlı.
    private(set) var caliyor = false

    private let motor = AVAudioEngine()
    private let oynatici = AVAudioPlayerNode()
    private var bagli = false
    private var kesintiGozlemcisi: NSObjectProtocol?

    private init() {}

    // MARK: - Aç / duraklat / kapat

    /// Ritim başladı: oturumu arka plana hazırla, sessiz döngüyü başlat.
    func basla() {
        let oturum = AVAudioSession.sharedInstance()
        do {
            try oturum.setCategory(.playback, mode: .default)
            try oturum.setActive(true)
        } catch {
            return
        }
        if !acik {
            komutlariKur()
            kesintiyiDinle()
            acik = true
        }
        sessizDonguyuBaslat()
    }

    /// Ritim durdu (kullanıcı durdurdu, hedefe varıldı): sessiz döngü susar ama
    /// kilit ekranındaki kontrol kalır, oradan yeniden başlatılabilir.
    func duraklat() {
        guard caliyor else { return }
        oynatici.stop()
        motor.stop()
        caliyor = false
        oranGuncelle(0)
    }

    /// Metronom ekranından çıkıldı: her şey eski hâline.
    func kapat() {
        duraklat()
        guard acik else { return }
        let merkez = MPRemoteCommandCenter.shared()
        [merkez.playCommand, merkez.pauseCommand, merkez.togglePlayPauseCommand].forEach { $0.removeTarget(nil) }
        if let g = kesintiGozlemcisi { NotificationCenter.default.removeObserver(g) }
        kesintiGozlemcisi = nil
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        let oturum = AVAudioSession.sharedInstance()
        try? oturum.setCategory(.ambient, options: [.mixWithOthers])
        try? oturum.setActive(true)
        acik = false
    }

    // MARK: - Kilit ekranı

    /// Kilit ekranındaki görsel: uygulamanın logosu (`Assets/Logo`).
    private lazy var kapak: MPMediaItemArtwork? = {
        guard let logo = UIImage(named: "Logo", in: Bundle(for: ZikirDepo.self), with: nil) else { return nil }
        return MPMediaItemArtwork(boundsSize: logo.size) { _ in logo }
    }()

    /// Kilit ekranında görünen bilgi: zikrin adı, altında kaçıncı çekildiği.
    func bilgiGuncelle(baslik: String, altSatir: String) {
        guard acik else { return }
        var bilgi: [String: Any] = [
            MPMediaItemPropertyTitle: baslik,
            MPMediaItemPropertyArtist: altSatir,
            MPNowPlayingInfoPropertyPlaybackRate: caliyor ? 1.0 : 0.0,
        ]
        if let kapak { bilgi[MPMediaItemPropertyArtwork] = kapak }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = bilgi
    }

    private func oranGuncelle(_ oran: Double) {
        guard var bilgi = MPNowPlayingInfoCenter.default().nowPlayingInfo else { return }
        bilgi[MPNowPlayingInfoPropertyPlaybackRate] = oran
        MPNowPlayingInfoCenter.default().nowPlayingInfo = bilgi
    }

    private func komutlariKur() {
        let merkez = MPRemoteCommandCenter.shared()
        merkez.playCommand.isEnabled = true
        merkez.pauseCommand.isEnabled = true
        merkez.togglePlayPauseCommand.isEnabled = true
        merkez.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.baslatIstegi?() }
            return .success
        }
        merkez.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.durdurIstegi?() }
            return .success
        }
        merkez.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.caliyor { self.durdurIstegi?() } else { self.baslatIstegi?() }
            }
            return .success
        }
    }

    /// Telefon çalarsa ya da başka bir uygulama sesi alırsa ritim durur;
    /// sessizce kaymak yerine.
    private func kesintiyiDinle() {
        kesintiGozlemcisi = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { [weak self] bildirim in
            guard let tur = bildirim.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  AVAudioSession.InterruptionType(rawValue: tur) == .began else { return }
            Task { @MainActor in self?.durdurIstegi?() }
        }
    }

    // MARK: - Sessiz döngü

    private func sessizDonguyuBaslat() {
        guard !caliyor,
              let bicim = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2),
              let tampon = AVAudioPCMBuffer(pcmFormat: bicim, frameCapacity: 4_410)
        else { return }
        tampon.frameLength = 4_410
        if let kanallar = tampon.floatChannelData {
            for k in 0..<Int(bicim.channelCount) {
                kanallar[k].update(repeating: 0, count: Int(tampon.frameLength))
            }
        }
        if !bagli {
            motor.attach(oynatici)
            motor.connect(oynatici, to: motor.mainMixerNode, format: bicim)
            bagli = true
        }
        do { try motor.start() } catch { return }
        oynatici.scheduleBuffer(tampon, at: nil, options: .loops)
        oynatici.play()
        caliyor = true
        oranGuncelle(1)
    }
}
