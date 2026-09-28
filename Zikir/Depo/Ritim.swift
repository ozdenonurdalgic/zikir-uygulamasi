import Foundation

/// Zikri belirlenen tempoda kendiliğinden süren ritim motoru.
///
/// ## Zamanlama neden `Timer` ile yapılmıyor
///
/// `Timer` her ateşlemede kendini "şimdi"ye göre yeniden kurar; ateşleme
/// gecikmesi bir sonrakinin başlangıcına eklenir ve hata birikir. Dakikada 60
/// vuruşta birkaç milisaniyelik gecikme bile yarım saatte duyulur bir kaymaya
/// döner — metronomun affetmediği tek şey budur.
///
/// Burada her vuruşun vakti **bir önceki vuruşun vaktine** eklenerek bulunur
/// (mutlak çapa). Tek tek vuruşlarda birkaç milisaniyelik sapma olsa bile
/// toplamda kayma olmaz: geciken bir vuruş, bir sonrakini öne çekmez.
/// Hızlanma da aynı düzenle çalışır; her vuruşta aralık yeniden hesaplanır.
///
/// ## Arka plan
///
/// Metronomun sesi açıkken ritim arka planda da sürer: `ArkaPlanRitim`
/// uygulamayı sessiz bir ses döngüsüyle uyanık tutar, bu zamanlayıcı da
/// işlemeye devam eder. Ses kapalıyken motor yalnızca önplanda çalışır —
/// titreşim (CoreHaptics) arka planda çalmaz.
@MainActor
final class Ritim: ObservableObject {

    /// Vuruş/dakika sınırları. Alt uç tefekkürle çekilen ağır zikir, üst uç
    /// hızlı tesbihat içindir.
    static let enDusukTempo: Double = 20
    static let enYuksekTempo: Double = 200

    /// Güvenlik freni: kimse durdurmazsa bu süre dolunca kendiliğinden durur.
    /// Sayaç kendiliğinden ilerlediği için, unutulan bir oturumun istatistiğe
    /// gerçekte çekilmemiş zikir yazması istenmez.
    static let enFazlaSure: TimeInterval = 45 * 60

    @Published private(set) var calisiyor = false
    @Published private(set) var vurusSayisi = 0
    /// O anki tempo (vuruş/dakika); hızlanma açıkken her vuruşta değişir.
    @Published private(set) var anlikTempo: Double = 60

    /// Her vuruşta çağrılır. `false` dönerse ritim durur (hedefe varmak gibi).
    var vurus: (@MainActor () -> Bool)?

    private var kaynak: DispatchSourceTimer?
    private var sonrakiVakit: DispatchTime = .now()
    private var baslangicTempo: Double = 60
    private var varisTempo: Double = 60
    private var hizlanmaSuresi: TimeInterval = 0
    private var gecenSure: TimeInterval = 0

    // MARK: - Başlat / durdur

    /// - Parameters:
    ///   - tempo: başlangıç temposu (vuruş/dakika).
    ///   - varis: hızlanmanın ulaşacağı tempo. `nil` ise tempo sabit kalır.
    ///   - hizlanmaSuresi: varış temposuna kaç saniyede çıkılacağı.
    func baslat(tempo: Double, varis: Double? = nil, hizlanmaSuresi sure: TimeInterval = 0) {
        durdur()

        baslangicTempo = Self.kirp(tempo)
        varisTempo = Self.kirp(varis ?? tempo)
        hizlanmaSuresi = max(0, sure)
        anlikTempo = baslangicTempo
        gecenSure = 0
        vurusSayisi = 0
        calisiyor = true

        let yeni = DispatchSource.makeTimerSource(queue: .main)
        yeni.setEventHandler { [weak self] in
            Task { @MainActor in self?.vurusZamani() }
        }
        kaynak = yeni

        // İlk vuruş için kısa bir nefes payı: parmak düğmeden kalkmadan
        // başlamasın.
        sonrakiVakit = .now() + 0.25
        yeni.schedule(deadline: sonrakiVakit, leeway: .milliseconds(1))
        yeni.resume()
    }

    func durdur() {
        kaynak?.cancel()
        kaynak = nil
        calisiyor = false
    }

    /// Tempoyu çalışırken değiştirir; ritim kesilmez, sıradaki vuruştan
    /// itibaren yeni aralık geçerli olur.
    func tempoDegistir(_ tempo: Double) {
        baslangicTempo = Self.kirp(tempo)
        if hizlanmaSuresi == 0 { varisTempo = baslangicTempo }
        if !calisiyor { anlikTempo = baslangicTempo }
    }

    // MARK: - Vuruş

    private func vurusZamani() {
        guard calisiyor else { return }

        vurusSayisi += 1
        let devam = vurus?() ?? true

        gecenSure += 60 / max(1, anlikTempo)

        guard devam, gecenSure < Self.enFazlaSure else {
            durdur()
            return
        }

        // Hızlanma: geçen süreye göre başlangıç temposundan varış temposuna
        // doğrusal geçiş. Tekkede zikrin yavaştan başlayıp açılması gibi.
        if hizlanmaSuresi > 0 {
            let oran = min(1, gecenSure / hizlanmaSuresi)
            anlikTempo = baslangicTempo + (varisTempo - baslangicTempo) * oran
        } else {
            anlikTempo = baslangicTempo
        }

        // Mutlak çapa: bir sonraki vuruşun vakti "şimdi"ye değil, bu vuruşun
        // planlanmış vaktine eklenir. Kayma böylece birikmez.
        sonrakiVakit = sonrakiVakit + (60 / anlikTempo)
        kaynak?.schedule(deadline: sonrakiVakit, leeway: .milliseconds(1))
    }

    private static func kirp(_ tempo: Double) -> Double {
        min(max(tempo, enDusukTempo), enYuksekTempo)
    }
}
