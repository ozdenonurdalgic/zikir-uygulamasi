import AVFoundation

// MARK: - Vuruş sesi

/// Zikir çekerken duyulan ses.
///
/// Sekizi hazır kayıt, sonuncusu (`motor`) uygulamanın kendi sentezlediği tık.
/// Kayıtlar `arac/ses_uret.py` ile çevrimdışı üretildi: gerçek zamanlı motorun
/// aksine orada hesap bütçesi yok, her ses fizikî modeline göre ayrıntılı
/// hesaplanabiliyor (davullarda dairesel membranın Bessel kip oranları ve
/// vuruş anındaki perde düşüşü, tel çalgılarda Karplus-Strong, tespih
/// tanesinde kip sentezi + tanenin sekip ikinci kez değmesi).
enum VurusSesi: String, Codable, CaseIterable, Identifiable {
    case kapali
    // Gerçek kayıtlardan ayrılmış vuruşlar
    case kayitTespih
    case kayitTespih2
    case kayitZippo
    case kayitZippo2
    case kayitZippo3
    case kayitZippo4
    case kayitCakmak
    case kayitTas
    case kayitTas2
    case kayitTasKayma
    case kayitTasKayma2
    case kayitDisli
    case kayitDisli2
    case kayitDisli3
    case kayitDisli4
    case kayitCark
    case kayitCark2
    case kayitKanat
    case kayitKanat2
    case kayitPop
    case kayitPop2
    /// 17 farklı su damlası kaydından, vuruş başına biri (sırayla, karışık sırada).
    case kayitSuDamlasi
    // Sentezlenenler
    case tespih
    case oltu
    case zippo
    case darbukaTek
    case darbukaDum
    case bendir
    case davul
    case ud
    case kanun
    /// Uygulamanın kendi ürettiği, ayarlanabilir tık.
    case motor

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali:        return "Kapalı"
        case .kayitTespih:   return "Tespih (kayıt)"
        case .kayitTespih2:  return "Tespih (kayıt 2)"
        case .kayitZippo:    return "Zippo (kayıt)"
        case .kayitZippo2:   return "Zippo kapak (kayıt)"
        case .kayitZippo3:   return "Zippo 3 (kayıt)"
        case .kayitZippo4:   return "Zippo 4 (kayıt)"
        case .kayitCakmak:   return "Çakmak (kayıt)"
        case .kayitTas:      return "Taş (kayıt)"
        case .kayitTas2:     return "Taş 2 (kayıt)"
        case .kayitTasKayma: return "Taş kayması (kayıt)"
        case .kayitTasKayma2: return "Taş kayması 2 (kayıt)"
        case .kayitDisli:    return "Dişli (kayıt)"
        case .kayitDisli2:   return "Dişli 2 (kayıt)"
        case .kayitDisli3:   return "Dişli 3 (kayıt)"
        case .kayitDisli4:   return "Dişli 4 (kayıt)"
        case .kayitCark:     return "Çark (kayıt)"
        case .kayitCark2:    return "Çark 2 (kayıt)"
        case .kayitKanat:    return "Kanat (kayıt)"
        case .kayitKanat2:   return "Kanat 2 (kayıt)"
        case .kayitPop:      return "Pop (kayıt)"
        case .kayitPop2:     return "Pop 2 (kayıt)"
        case .kayitSuDamlasi: return "Su damlası (kayıt)"
        case .tespih:     return "Tespih tanesi (sentez)"
        case .oltu:       return "Oltu taşı"
        case .zippo:      return "Zippo"
        case .darbukaTek: return "Darbuka (tek)"
        case .darbukaDum: return "Darbuka (düm)"
        case .bendir:     return "Bendir"
        case .davul:      return "Ramazan davulu"
        case .ud:         return "Ud"
        case .kanun:      return "Kanun"
        case .motor:      return "Kendi sesini kur"
        }
    }

    var aciklama: String {
        switch self {
        case .kapali:        return "Vuruşlarda ses yok."
        case .kayitTespih,
             .kayitTespih2:  return "Gerçek tespih kaydından ayrılmış tek tane."
        case .kayitZippo,
             .kayitZippo3,
             .kayitZippo4:   return "Gerçek zippo kaydından; çelik kapak."
        case .kayitZippo2:   return "Zippo kapağının kapanışı."
        case .kayitCakmak:   return "Çakmak taşı; kısa ve kuru."
        case .kayitTas,
             .kayitTas2:     return "Taş düşmesi kaydından tek darbe."
        case .kayitTasKayma,
             .kayitTasKayma2: return "Taşın taşa sürtmesi; biraz daha uzun."
        case .kayitDisli,
             .kayitDisli2,
             .kayitDisli3,
             .kayitDisli4:   return "Mekanik dişli tıkı; net ve kısa."
        case .kayitCark,
             .kayitCark2:    return "Bisiklet çarkı; tırtıllı ve kuru."
        case .kayitKanat,
             .kayitKanat2:   return "Kanat çırpışı; yumuşak ve havalı."
        case .kayitPop,
             .kayitPop2:     return "Yuvarlak, yumuşak pop."
        case .kayitSuDamlasi: return "17 farklı damla kaydından, her vuruşta biri çalar."
        case .tespih:     return "Sıkıştırılmış tane; kısa, orta tiz."
        case .oltu:       return "Siyah kehribar; daha tok ve biraz uzun."
        case .zippo:      return "İnce çelik kapak; parlak ve çınlayan."
        case .darbukaTek: return "Kenara vuruş; keskin ve kısa."
        case .darbukaDum: return "Ortaya vuruş; derin ve tok."
        case .bendir:     return "Çerçeve davul; altındaki telin vızıltısıyla."
        case .davul:      return "Büyük davul, keçe tokmak; derin."
        case .ud:         return "Naylon tel, geniş ahşap gövde; sıcak."
        case .kanun:      return "Üç telli koro; metalik parıltılı."
        case .motor:      return "Perde, tokluk, ton, doku ve uzunluğu kendin ayarla."
        }
    }

    /// `Zikir/Sesler/` içindeki dosya adı. `motor` ve `kapali` için yok.
    var dosya: String? {
        switch self {
        case .kayitTespih:   return "kayit_tespih"
        case .kayitTespih2:  return "kayit_tespih2"
        case .kayitZippo:    return "kayit_zippo"
        case .kayitZippo2:   return "kayit_zippo2"
        case .kayitZippo3:   return "kayit_zippo3"
        case .kayitZippo4:   return "kayit_zippo4"
        case .kayitCakmak:   return "kayit_cakmak"
        case .kayitTas:      return "kayit_tas"
        case .kayitTas2:     return "kayit_tas2"
        case .kayitTasKayma: return "kayit_tas_kayma"
        case .kayitTasKayma2: return "kayit_tas_kayma2"
        case .kayitDisli:    return "kayit_disli"
        case .kayitDisli2:   return "kayit_disli2"
        case .kayitDisli3:   return "kayit_disli3"
        case .kayitDisli4:   return "kayit_disli4"
        case .kayitCark:     return "kayit_cark"
        case .kayitCark2:    return "kayit_cark2"
        case .kayitKanat:    return "kayit_kanat"
        case .kayitKanat2:   return "kayit_kanat2"
        case .kayitPop:      return "kayit_pop"
        case .kayitPop2:     return "kayit_pop2"
        case .tespih:     return "tespih_tanesi"
        case .oltu:       return "oltu_tasi"
        case .zippo:      return "zippo"
        case .darbukaTek: return "darbuka_tek"
        case .darbukaDum: return "darbuka_dum"
        case .bendir:     return "bendir"
        case .davul:      return "ramazan_davulu"
        case .ud:         return "ud"
        case .kanun:      return "kanun"
        case .kapali, .motor, .kayitSuDamlasi: return nil
        }
    }

    /// `kayitSuDamlasi` gibi, aynı sesin birden çok kaydı olduğunda: her
    /// vuruşta bunlardan biri seçilsin diye dosya adları listesi. `dosya`
    /// tekil dosyaya bağlı bütün sesler için burası nil kalır.
    var varyantlar: [String]? {
        switch self {
        case .kayitSuDamlasi:
            return (1...17).map { String(format: "su_damlasi_%02d", $0) }
        default:
            return nil
        }
    }

    /// Gerçek kayıttan ayrılmış sesler mi, sentez mi.
    var kayitMi: Bool { rawValue.hasPrefix("kayit") }

    /// Ayarlarda önce kayıtlar, sonra sentezler; motor en sonda ayrı durur.
    static let kayitlar: [VurusSesi] = allCases.filter { ($0.dosya != nil || $0.varyantlar != nil) && $0.kayitMi }
    static let sentezler: [VurusSesi] = allCases.filter { $0.dosya != nil && !$0.kayitMi }
    static let hazirlar: [VurusSesi] = kayitlar + sentezler
}

// MARK: - Arka plan sesi

/// Zen ekranında fonda dönen ses.
enum ArkaSes: String, Codable, CaseIterable, Identifiable {
    case kapali
    case yagmur
    case kus

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .kapali: return "Kapalı"
        case .yagmur: return "Yağmur"
        case .kus:    return "Kuş sesi"
        }
    }

    var dosya: String? {
        switch self {
        case .kapali: return nil
        case .yagmur: return "yagmur"
        case .kus:    return "kus"
        }
    }
}

// MARK: - Çalar

/// Hazır ses kayıtlarını çalar.
///
/// ## Neden çalıcı havuzu
///
/// Hızlı çekilirken bir vuruşun sesi bitmeden diğeri gelir. Tek bir çalıcı
/// olsaydı her yeni vuruş öncekini keserdi ve ses "kekelerdi". Burada her ses
/// için birkaç çalıcı tutulur, sırayla kullanılır; kuyruklar üst üste biner.
///
/// ## Neden dosyalar önceden açılıyor
///
/// `AVAudioPlayer` kurulumu diskten okuma yapar; ilk vuruşta yapılırsa o vuruş
/// gecikmeli duyulur. Ses seçilir seçilmez çalıcılar hazırlanır ve
/// `prepareToPlay()` ile tampon doldurulur.
@MainActor
final class StokSesCalar {

    static let paylasilan = StokSesCalar()

    private var havuz: [String: [AVAudioPlayer]] = [:]
    private var siradaki: [String: Int] = [:]
    private var arkaCalar: AVAudioPlayer?
    private var oturumAcik = false

    private static let havuzBoyu = 6

    private init() {}

    // MARK: Oturum

    /// `.ambient`: sessiz moddayken susar (klavye tıkı gibi davranır) ve başka
    /// uygulamanın sesini kesmez. Zikir çekerken müzik dinleyen biri için önemli.
    private func oturumuAc() {
        guard !oturumAcik else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        oturumAcik = true
    }

    // MARK: Vuruş sesi

    /// Bu sesin havuzdaki anahtarı: tekil dosyada dosya adı, birden çok
    /// kaydı olan seslerde (`varyantlar`) `rawValue`. `kapali`/`motor` için nil.
    private func havuzAnahtari(_ ses: VurusSesi) -> String? {
        ses.varyantlar != nil ? ses.rawValue : ses.dosya
    }

    /// Seçili sesi belleğe alır. Ayarlar değiştiğinde ve ekran açılırken çağrılır.
    ///
    /// `varyantlar` doluysa (ör. `kayitSuDamlasi`) havuz, aynı dosyanın
    /// `havuzBoyu` kopyası yerine bütün farklı kayıtlardan birer çalıcıyla
    /// kurulur — hem üst üste binmeyi hem de vuruştan vuruşa doğal çeşitliliği
    /// aynı anda çözer. Sıra bir kere karıştırılır: ne art arda aynı kayıt
    /// tekrar eder, ne de her oturumda aynı sabit sırayla gider.
    func hazirla(_ ses: VurusSesi, sesSeviyesi: Double = 1.0) {
        guard let anahtar = havuzAnahtari(ses) else { return }
        oturumuAc()
        guard havuz[anahtar] == nil else {
            havuz[anahtar]?.forEach { $0.volume = Float(sesSeviyesi) }
            return
        }

        var calicilar: [AVAudioPlayer] = []
        if let varyantlar = ses.varyantlar {
            for dosya in varyantlar.shuffled() {
                guard let url = Self.url(dosya),
                      let c = try? AVAudioPlayer(contentsOf: url) else { continue }
                c.volume = Float(sesSeviyesi)
                c.prepareToPlay()
                calicilar.append(c)
            }
        } else if let dosya = ses.dosya, let url = Self.url(dosya) {
            for _ in 0..<Self.havuzBoyu {
                guard let c = try? AVAudioPlayer(contentsOf: url) else { continue }
                c.volume = Float(sesSeviyesi)
                c.prepareToPlay()
                calicilar.append(c)
            }
        }
        havuz[anahtar] = calicilar
        siradaki[anahtar] = 0
    }

    /// Bir vuruş çalar.
    func cal(_ ses: VurusSesi, sesSeviyesi: Double = 1.0) {
        guard let anahtar = havuzAnahtari(ses) else { return }
        if havuz[anahtar] == nil { hazirla(ses, sesSeviyesi: sesSeviyesi) }
        guard let calicilar = havuz[anahtar], !calicilar.isEmpty else { return }

        let indeks = (siradaki[anahtar] ?? 0) % calicilar.count
        siradaki[anahtar] = indeks + 1
        let calici = calicilar[indeks]
        calici.volume = Float(sesSeviyesi)
        calici.currentTime = 0
        calici.play()
    }

    /// Ayarlar ekranındaki önizleme.
    func onizle(_ ses: VurusSesi, sesSeviyesi: Double = 1.0) {
        hazirla(ses, sesSeviyesi: sesSeviyesi)
        cal(ses, sesSeviyesi: sesSeviyesi)
    }

    // MARK: Arka plan

    /// Zen ekranının fon sesini başlatır. Kayıt dikişsiz döngü olacak şekilde
    /// üretildi (son saniye başla çapraz geçiştirildi), bu yüzden sonsuz
    /// tekrarda ek bir işlem gerekmiyor.
    func arkaBaslat(_ ses: ArkaSes, seviye: Double) {
        guard let dosya = ses.dosya, let url = Self.url(dosya) else {
            arkaDurdur()
            return
        }
        oturumuAc()

        if arkaCalar == nil || arkaCalar?.url != url {
            arkaDurdur()
            arkaCalar = try? AVAudioPlayer(contentsOf: url)
            arkaCalar?.numberOfLoops = -1
            arkaCalar?.prepareToPlay()
        }
        arkaCalar?.volume = Float(seviye)
        if arkaCalar?.isPlaying == false { arkaCalar?.play() }
    }

    func arkaSeviye(_ seviye: Double) {
        arkaCalar?.volume = Float(seviye)
    }

    func arkaDurdur() {
        arkaCalar?.stop()
        arkaCalar = nil
    }

    // MARK: Yardımcı

    /// Sesler pakete **klasör referansı** olarak konuldu; böylece yeni bir ses
    /// eklemek için Xcode proje dosyasına dokunmak gerekmiyor.
    ///
    /// Kısa vuruşlar sıkıştırılmamış `.wav`: çözme gecikmesi olmasın, ilk
    /// vuruş bile anında duyulsun. Uzun fon döngüleri `.m4a`: 5 MB yerine
    /// 320 KB yer kaplıyorlar ve fonda birkaç milisaniyelik gecikme sorun değil.
    private static let uzantilar = ["wav", "m4a"]

    private static func url(_ ad: String) -> URL? {
        for uzanti in uzantilar {
            if let u = Bundle.main.url(forResource: ad, withExtension: uzanti, subdirectory: "Sesler") {
                return u
            }
            if let u = Bundle.main.url(forResource: ad, withExtension: uzanti) {
                return u
            }
        }
        return nil
    }

    /// Ses dosyası pakette gerçekten var mı — ayarlarda uyarı göstermek için.
    static func dosyaVar(_ ses: VurusSesi) -> Bool {
        if let varyantlar = ses.varyantlar {
            return varyantlar.contains { url($0) != nil }
        }
        guard let d = ses.dosya else { return true }
        return url(d) != nil
    }
}

// MARK: - Ortak giriş

extension StokSesCalar {

    /// **Vuruş sesinin tek kapısı.** Ayara bakıp ya hazır kaydı çalar ya da
    /// sentez motorunu. Ekranlar hangisinin seçili olduğunu bilmek zorunda
    /// kalmasın diye bütün çağrılar buradan geçer.
    static func vurusCal(_ ayarlar: Ayarlar) {
        guard ayarlar.sesAcik, ayarlar.vurusSesi != .kapali else { return }
        if ayarlar.vurusSesi == .motor {
            TespihSesi.paylasilan.cal()
        } else {
            paylasilan.cal(ayarlar.vurusSesi, sesSeviyesi: ayarlar.sesSeviyesi)
        }
    }

    /// Ekran açılırken çağrılır. Ses kapalıysa hiçbir şeye dokunulmaz: ne
    /// motor kurulur ne dosya açılır. Sesi kullanmayan biri bu bedeli ödemesin.
    static func gerekirseHazirla(_ ayarlar: Ayarlar, zorla: Bool = false) {
        guard zorla || ayarlar.sesAcik else { return }
        if ayarlar.vurusSesi == .motor {
            TespihSesi.gerekirseHazirla(ayarlar, zorla: true)
        } else if ayarlar.vurusSesi != .kapali {
            Task { @MainActor in
                paylasilan.hazirla(ayarlar.vurusSesi, sesSeviyesi: ayarlar.sesSeviyesi)
            }
        }
    }

    /// Ayarlar ekranındaki önizleme — ses kapalıyken de duyulur.
    static func onizle(_ ayarlar: Ayarlar) {
        if ayarlar.vurusSesi == .motor {
            TespihSesi.paylasilan.onizle(SesParametreleri(ayarlar: ayarlar))
        } else if ayarlar.vurusSesi != .kapali {
            paylasilan.onizle(ayarlar.vurusSesi, sesSeviyesi: ayarlar.sesSeviyesi)
        }
    }
}
