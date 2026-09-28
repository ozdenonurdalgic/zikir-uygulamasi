import Foundation
import SwiftUI

// MARK: - Vuruş sonucu

/// Bir artırmanın ardından ne olduğunu bildirir; titreşimi ekran buna göre seçer.
enum VurusSonucu: Equatable {
    case normal
    case doruk(Int)      // kaçıncı doruk noktasına gelindi
    case hedef           // hedefe ulaşıldı
}

// MARK: - Yerleşik zikir düzenlemesi

/// Kullanıcının yerleşik (kendi eklemediği) bir zikirde değiştirdiği metin
/// alanları. Hedef ayrı tutulur (`ozelHedefler`) — bu yalnızca metinler içindir.
struct ZikirDuzenlemesi: Codable, Hashable {
    var arapca: String
    var okunus: String
    var anlam: String
    var kaynak: String
    var etiket: String
    var icsellestirme: String
    /// Ekranlarda `okunus` yerine tercih edilen tam okunuş (bkz. `Zikir.gosterilecekOkunus`).
    var okunusTam: String = ""
    /// Ekranlarda `anlam` yerine tercih edilen tam meal (bkz. `Zikir.gosterilecekAnlam`).
    var meal: String = ""

    init(arapca: String, okunus: String, anlam: String, kaynak: String,
         etiket: String, icsellestirme: String, okunusTam: String = "", meal: String = "") {
        self.arapca = arapca
        self.okunus = okunus
        self.anlam = anlam
        self.kaynak = kaynak
        self.etiket = etiket
        self.icsellestirme = icsellestirme
        self.okunusTam = okunusTam
        self.meal = meal
    }

    /// Hoşgörülü çözümleme — bkz. `Zikir.init(from:)`, aynı gerekçe.
    /// **Yeni bir alan eklerken buraya da bir satır ekle.**
    init(from decoder: Decoder) throws {
        let kap = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            arapca: try kap.decodeIfPresent(String.self, forKey: .arapca) ?? "",
            okunus: try kap.decodeIfPresent(String.self, forKey: .okunus) ?? "",
            anlam: try kap.decodeIfPresent(String.self, forKey: .anlam) ?? "",
            kaynak: try kap.decodeIfPresent(String.self, forKey: .kaynak) ?? "",
            etiket: try kap.decodeIfPresent(String.self, forKey: .etiket) ?? "",
            icsellestirme: try kap.decodeIfPresent(String.self, forKey: .icsellestirme) ?? "",
            okunusTam: try kap.decodeIfPresent(String.self, forKey: .okunusTam) ?? "",
            meal: try kap.decodeIfPresent(String.self, forKey: .meal) ?? ""
        )
    }
}

// MARK: - Diskteki biçim

private struct DiskVerisi: Codable {
    var surum: Int = 1
    var ayarlar: Ayarlar = .varsayilan
    var kullaniciZikirleri: [Zikir] = []
    var sayaclar: [String: Int] = [:]
    /// "yyyy-MM-dd" → (zikirID → adet)
    var gunlukler: [String: [String: Int]] = [:]
    var oturumlar: [Oturum] = []
    var gunVirdleri: [GunVirdi] = GunZikirleri.varsayilan
    var favoriler: [String] = []
    var seciliZikirID: String = "temel-subhanallah"
    /// Yerleşik zikirlerin hedefini kullanıcı değiştirdiyse burada tutulur.
    var ozelHedefler: [String: Int] = [:]
    /// Yerleşik zikirlerin metin alanlarını kullanıcı değiştirdiyse burada tutulur.
    var ozelDuzenlemeler: [String: ZikirDuzenlemesi] = [:]
    var virdDurumu: VirdDurumu = .bos
    /// Virdin tamamlandığı günler ("yyyy-MM-dd") — devam serisi buradan hesaplanır.
    var virdTamamlananGunler: [String] = []
    /// Yalnızca dışa aktarılan yedeklerde dolu olur; geri yükleme ekranında
    /// "bu yedek ne zaman alınmış" diye gösterilir.
    var yedekTarihi: Date? = nil
    var hedefler: [Hedef] = []
    /// **Eski biçim.** Klasör katmanı kaldırıldı; bu alan yalnızca eski
    /// kayıtları okuyup düzleştirmek için duruyor, yeni kayıtlarda boş yazılır.
    var hedefKlasorleri: [HedefKlasoru] = []
    var hatirlaticilar: [Hatirlatici] = []
}

extension DiskVerisi {
    /// Bkz. `Ayarlar.init(from:)` — aynı gerekçe. Swift'in ürettiği
    /// çözümleyici eksik bir alanda hata fırlattığı için, uygulamaya yeni bir
    /// alan eklendiğinde eski kayıt bütünüyle okunamaz hâle gelirdi; burada
    /// her alan `decodeIfPresent` ile okunur, eksik olan varsayılanına düşer.
    ///
    /// **Yeni bir alan eklerken buraya da bir satır ekle.**
    init(from decoder: Decoder) throws {
        let kap = try decoder.container(keyedBy: CodingKeys.self)
        let v = DiskVerisi()
        self.init()

        surum = try kap.decodeIfPresent(Int.self, forKey: .surum) ?? v.surum
        ayarlar = try kap.decodeIfPresent(Ayarlar.self, forKey: .ayarlar) ?? v.ayarlar
        kullaniciZikirleri = try kap.decodeIfPresent([Zikir].self, forKey: .kullaniciZikirleri) ?? v.kullaniciZikirleri
        sayaclar = try kap.decodeIfPresent([String: Int].self, forKey: .sayaclar) ?? v.sayaclar
        gunlukler = try kap.decodeIfPresent([String: [String: Int]].self, forKey: .gunlukler) ?? v.gunlukler
        oturumlar = try kap.decodeIfPresent([Oturum].self, forKey: .oturumlar) ?? v.oturumlar
        gunVirdleri = try kap.decodeIfPresent([GunVirdi].self, forKey: .gunVirdleri) ?? v.gunVirdleri
        favoriler = try kap.decodeIfPresent([String].self, forKey: .favoriler) ?? v.favoriler
        seciliZikirID = try kap.decodeIfPresent(String.self, forKey: .seciliZikirID) ?? v.seciliZikirID
        ozelHedefler = try kap.decodeIfPresent([String: Int].self, forKey: .ozelHedefler) ?? v.ozelHedefler
        ozelDuzenlemeler = try kap.decodeIfPresent([String: ZikirDuzenlemesi].self, forKey: .ozelDuzenlemeler) ?? v.ozelDuzenlemeler
        virdDurumu = try kap.decodeIfPresent(VirdDurumu.self, forKey: .virdDurumu) ?? v.virdDurumu
        virdTamamlananGunler = try kap.decodeIfPresent([String].self, forKey: .virdTamamlananGunler) ?? v.virdTamamlananGunler
        yedekTarihi = try kap.decodeIfPresent(Date.self, forKey: .yedekTarihi) ?? v.yedekTarihi
        hedefler = try kap.decodeIfPresent([Hedef].self, forKey: .hedefler) ?? v.hedefler
        hedefKlasorleri = try kap.decodeIfPresent([HedefKlasoru].self, forKey: .hedefKlasorleri) ?? v.hedefKlasorleri
        hatirlaticilar = try kap.decodeIfPresent([Hatirlatici].self, forKey: .hatirlaticilar) ?? v.hatirlaticilar
    }
}

// MARK: - Depo

@MainActor
final class ZikirDepo: ObservableObject {

    @Published private(set) var kullaniciZikirleri: [Zikir] = []
    @Published private(set) var sayaclar: [String: Int] = [:]
    @Published private(set) var gunlukler: [String: [String: Int]] = [:]
    @Published private(set) var oturumlar: [Oturum] = []
    @Published var gunVirdleri: [GunVirdi] = GunZikirleri.varsayilan
    @Published var favoriler: Set<String> = []
    @Published var seciliZikirID: String = "temel-subhanallah"
    @Published private(set) var ozelHedefler: [String: Int] = [:]
    @Published private(set) var ozelDuzenlemeler: [String: ZikirDuzenlemesi] = [:]
    @Published private(set) var virdDurumu: VirdDurumu = .bos
    @Published private(set) var virdTamamlananGunler: Set<String> = []
    @Published private(set) var hedefler: [Hedef] = []
    @Published private(set) var hatirlaticilar: [Hatirlatici] = []

    @Published var ayarlar: Ayarlar = .varsayilan {
        didSet { if !yukleniyor, ayarlar != oldValue { kaydetGecikmeli() } }
    }

    /// Diskten okuma sırasında didSet'in gereksiz kayıt tetiklemesini engeller.
    private var yukleniyor = false

    /// Aktif oturumun başlangıcı — istatistik kaydı için.
    private var oturumBaslangici: [String: Date] = [:]
    private var kaydetGorevi: Task<Void, Never>?

    // MARK: Kurulum

    init(diskeYaz: Bool = true) {
        self.diskeYaz = diskeYaz
        yukle()
    }

    private let diskeYaz: Bool

    private static let dosyaAdi = "ZikirVerisi.json"

    private var dosyaURL: URL? {
        guard let klasor = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        ).first else { return nil }
        if !FileManager.default.fileExists(atPath: klasor.path) {
            try? FileManager.default.createDirectory(at: klasor, withIntermediateDirectories: true)
        }
        return klasor.appendingPathComponent(Self.dosyaAdi)
    }

    // MARK: - Zikir listesi

    /// Yerleşik + kullanıcı zikirlerinin tamamı, kullanıcının hedef ve metin
    /// düzenlemeleri uygulanmış hâlde.
    var tumZikirler: [Zikir] {
        (HazirZikirler.hepsi + kullaniciZikirleri).map { zikir in
            var kopya = zikir
            if let ozel = ozelHedefler[zikir.id] { kopya.hedef = ozel }
            if let duzenleme = ozelDuzenlemeler[zikir.id] {
                kopya.arapca = duzenleme.arapca
                kopya.okunus = duzenleme.okunus
                kopya.anlam = duzenleme.anlam
                kopya.kaynak = duzenleme.kaynak
                kopya.etiket = duzenleme.etiket
                kopya.icsellestirme = duzenleme.icsellestirme
                kopya.okunusTam = duzenleme.okunusTam
                kopya.meal = duzenleme.meal
            }
            return kopya
        }
    }

    func zikir(_ id: String) -> Zikir? { tumZikirler.first { $0.id == id } }

    var seciliZikir: Zikir {
        zikir(seciliZikirID) ?? tumZikirler.first ?? HazirZikirler.temel[0]
    }

    func zikirler(kategori: ZikirKategori) -> [Zikir] {
        tumZikirler.filter { $0.kategori == kategori }
    }

    func ara(_ metin: String) -> [Zikir] {
        let sorgu = metin.trimmingCharacters(in: .whitespacesAndNewlines).localizedLowercase
        guard !sorgu.isEmpty else { return tumZikirler }
        return tumZikirler.filter {
            $0.okunus.localizedLowercase.contains(sorgu)
            || $0.anlam.localizedLowercase.contains(sorgu)
            || $0.arapca.contains(sorgu)
            || String($0.ebced).contains(sorgu)
        }
    }

    // MARK: - Sayaç

    func sayac(_ id: String) -> Int { sayaclar[id] ?? 0 }

    /// Sayacı bir artırır ve ne olduğunu bildirir.
    @discardableResult
    func artir(_ zikir: Zikir) -> VurusSonucu {
        if oturumBaslangici[zikir.id] == nil { oturumBaslangici[zikir.id] = Date() }

        let yeni = sayac(zikir.id) + 1
        sayaclar[zikir.id] = yeni
        gunlugeEkle(zikirID: zikir.id, adet: 1)
        kaydetGecikmeli()

        // Her devir sonunda (100, 200, 300…) — halka baştan dolar.
        if zikir.devirBitti(yeni) {
            oturumuKapat(zikir)
            if ayarlar.hedefteOtomatikSifirla { sayaclar[zikir.id] = 0 }
            return .hedef
        }
        let aralik = ayarlar.dorukAraligi
        if aralik > 0, yeni % aralik == 0 {
            return .doruk(yeni / aralik)
        }
        return .normal
    }

    /// Sayacı bir azaltır. Sıfırın altına inmez ve günlük toplamdan da düşer.
    @discardableResult
    func azalt(_ zikir: Zikir) -> Bool {
        let mevcut = sayac(zikir.id)
        guard mevcut > 0 else { return false }
        sayaclar[zikir.id] = mevcut - 1
        gunlugeEkle(zikirID: zikir.id, adet: -1)
        kaydetGecikmeli()
        return true
    }

    /// Sayacı sıfırlar; o ana kadarki çekim istatistiklerde kalır.
    func sifirla(_ zikir: Zikir) {
        oturumuKapat(zikir)
        sayaclar[zikir.id] = 0
        kaydetGecikmeli()
    }

    /// Bütün sayaçları sıfırlar (istatistikler korunur).
    func tumSayaclariSifirla() {
        for zikir in tumZikirler where sayac(zikir.id) > 0 { oturumuKapat(zikir) }
        sayaclar = [:]
        kaydetGecikmeli()
    }

    private func oturumuKapat(_ zikir: Zikir) {
        let adet = sayac(zikir.id)
        guard adet > 0 else { oturumBaslangici[zikir.id] = nil; return }
        let oturum = Oturum(
            zikirID: zikir.id,
            zikirAdi: zikir.okunus,
            adet: adet,
            hedef: zikir.hedef,
            baslangic: oturumBaslangici[zikir.id] ?? Date(),
            bitis: Date()
        )
        oturumlar.insert(oturum, at: 0)
        if oturumlar.count > 300 { oturumlar = Array(oturumlar.prefix(300)) }
        oturumBaslangici[zikir.id] = nil
    }

    // MARK: - Sonradan ekleme

    /// Uygulama dışında çekilenleri (tespihle, uygulamayı açmayı unutarak)
    /// sonradan kaydeder. Adet seçilen günün kaydına yazılır; istatistik, gün
    /// serisi ve Hedeflerim oradan hesaplandığı için kendiliğinden güncellenir.
    /// `sayacaEkle` açıksa sayaç da o kadar ilerler (kaldığı yerden devam).
    /// Kayıt, istatistikte ayrı görünsün ve geri alınabilsin diye `elle`
    /// işaretli bir oturum olarak da tutulur.
    func sonradanEkle(_ zikir: Zikir, adet: Int, tarih: Date, sayacaEkle: Bool) {
        guard adet > 0 else { return }
        let anahtar = gunAnahtari(tarih)
        var gun = gunlukler[anahtar] ?? [:]
        gun[zikir.id] = (gun[zikir.id] ?? 0) + adet
        gunlukler[anahtar] = gun
        if sayacaEkle { sayaclar[zikir.id] = sayac(zikir.id) + adet }

        let takvim = Calendar.current
        let an = takvim.isDateInToday(tarih)
            ? Date()
            : takvim.date(bySettingHour: 12, minute: 0, second: 0, of: tarih) ?? tarih
        var kayit = Oturum(zikirID: zikir.id, zikirAdi: zikir.okunus, adet: adet,
                           hedef: zikir.hedef, baslangic: an, bitis: an)
        kayit.elle = true
        kayit.sayacaEklendi = sayacaEkle
        // Liste yeniden eskiye; geçmiş bir güne eklenen kayıt kendi yerine girer.
        let yer = oturumlar.firstIndex { $0.bitis < an } ?? oturumlar.endIndex
        oturumlar.insert(kayit, at: yer)
        if oturumlar.count > 300 { oturumlar = Array(oturumlar.prefix(300)) }
        kaydetGecikmeli()
    }

    /// Sonradan eklenmiş bir kaydı geri alır: o günün toplamından ve
    /// (eklenirken işlendiyse) sayaçtan düşer.
    func elleKaydiSil(_ kayit: Oturum) {
        guard kayit.elleMi, let i = oturumlar.firstIndex(where: { $0.id == kayit.id }) else { return }
        let anahtar = gunAnahtari(kayit.bitis)
        var gun = gunlukler[anahtar] ?? [:]
        gun[kayit.zikirID] = max(0, (gun[kayit.zikirID] ?? 0) - kayit.adet)
        gunlukler[anahtar] = gun
        if kayit.sayacaEklendi == true {
            sayaclar[kayit.zikirID] = max(0, sayac(kayit.zikirID) - kayit.adet)
        }
        oturumlar.remove(at: i)
        kaydetGecikmeli()
    }

    /// Ekrandan çıkarken açık oturumu kapatmak için.
    func acikOturumlariKapat() {
        for (id, _) in oturumBaslangici {
            if let zikir = zikir(id) { oturumuKapat(zikir) }
        }
        kaydetHemen()
    }

    // MARK: - Hedef düzenleme

    func hedefBelirle(_ zikir: Zikir, hedef: Int) {
        let temiz = max(0, hedef)
        if zikir.kullaniciZikri {
            guard let indeks = kullaniciZikirleri.firstIndex(where: { $0.id == zikir.id }) else { return }
            kullaniciZikirleri[indeks].hedef = temiz
        } else {
            ozelHedefler[zikir.id] = temiz
        }
        kaydetGecikmeli()
    }

    func hedefiVarsayilanaDondur(_ zikir: Zikir) {
        ozelHedefler.removeValue(forKey: zikir.id)
        kaydetGecikmeli()
    }

    // MARK: - Kullanıcı zikirleri

    func ekle(_ zikir: Zikir) {
        kullaniciZikirleri.append(zikir)
        kaydetGecikmeli()
    }

    /// Var olan bir zikri günceller. Kullanıcının kendi zikriyse doğrudan
    /// listede değişir; yerleşik bir zikirse `ozelDuzenlemeler`e bir
    /// düzenleme olarak yazılır — kaynak koddaki tanım hiç değişmez.
    func guncelle(_ zikir: Zikir) {
        if zikir.kullaniciZikri {
            guard let indeks = kullaniciZikirleri.firstIndex(where: { $0.id == zikir.id }) else { return }
            kullaniciZikirleri[indeks] = zikir
        } else {
            ozelHedefler[zikir.id] = zikir.hedef
            ozelDuzenlemeler[zikir.id] = ZikirDuzenlemesi(
                arapca: zikir.arapca, okunus: zikir.okunus, anlam: zikir.anlam,
                kaynak: zikir.kaynak, etiket: zikir.etiket, icsellestirme: zikir.icsellestirme,
                okunusTam: zikir.okunusTam, meal: zikir.meal
            )
        }
        kaydetGecikmeli()
    }

    /// Yerleşik bir zikrin metin ve hedef düzenlemesini siler; orijinal
    /// tanımına döner.
    func zikirDuzenlemesiniSil(_ zikir: Zikir) {
        ozelDuzenlemeler.removeValue(forKey: zikir.id)
        ozelHedefler.removeValue(forKey: zikir.id)
        kaydetGecikmeli()
    }

    func sil(_ zikir: Zikir) {
        kullaniciZikirleri.removeAll { $0.id == zikir.id }
        sayaclar.removeValue(forKey: zikir.id)
        favoriler.remove(zikir.id)
        for indeks in gunVirdleri.indices {
            gunVirdleri[indeks].zikirIDleri.removeAll { $0 == zikir.id }
        }
        if seciliZikirID == zikir.id { seciliZikirID = HazirZikirler.temel[0].id }
        kaydetGecikmeli()
    }

    func favoriDegistir(_ zikir: Zikir) {
        if favoriler.contains(zikir.id) { favoriler.remove(zikir.id) }
        else { favoriler.insert(zikir.id) }
        kaydetGecikmeli()
    }

    var favoriZikirler: [Zikir] { tumZikirler.filter { favoriler.contains($0.id) } }

    // MARK: - Gün virdi

    func virt(gun: Int) -> GunVirdi {
        gunVirdleri.first { $0.gun == gun }
        ?? GunVirdi(gun: gun, zikirIDleri: [], not: "")
    }

    var bugunkuVirt: GunVirdi { virt(gun: GunZikirleri.bugun()) }

    func virdeEkle(gun: Int, zikirID: String) {
        guard let indeks = gunVirdleri.firstIndex(where: { $0.gun == gun }) else { return }
        guard !gunVirdleri[indeks].zikirIDleri.contains(zikirID) else { return }
        gunVirdleri[indeks].zikirIDleri.append(zikirID)
        kaydetGecikmeli()
    }

    func virttenCikar(gun: Int, zikirID: String) {
        guard let indeks = gunVirdleri.firstIndex(where: { $0.gun == gun }) else { return }
        gunVirdleri[indeks].zikirIDleri.removeAll { $0 == zikirID }
        kaydetGecikmeli()
    }

    func virdiVarsayilanaDondur() {
        gunVirdleri = GunZikirleri.varsayilan
        kaydetGecikmeli()
    }

    // MARK: - Vird

    /// Şu an takip edilen vird.
    var aktifVird: Vird { Virdler.vird(virdDurumu.virdID) ?? Virdler.ucKapi }

    /// Seçilebilecek bütün virdler.
    var virdListesi: [Vird] { Virdler.hepsi }

    /// Bir virdin belirli bir güne ait tamamlanma anahtarı.
    private func virdGunAnahtari(_ virdID: String, _ tarih: Date = Date()) -> String {
        "\(virdID)|\(gunAnahtari(tarih))"
    }

    /// Farklı bir virde geçer; o virdin bugünkü ilerlemesi sıfırdan başlar
    /// (daha önce bugün tamamlanmışsa tamamlandı ekranı gösterilir).
    func virdSec(_ id: String) {
        guard id != virdDurumu.virdID, Virdler.vird(id) != nil else { return }
        let bugun = gunAnahtari()
        virdDurumu = VirdDurumu(
            virdID: id,
            gun: bugun,
            adimIndeksi: 0,
            adimSayaci: 0,
            tamamlandi: virdTamamlananGunler.contains(virdGunAnahtari(id))
        )
        kaydetHemen()
    }

    /// Gün değiştiyse ilerlemeyi başa alır. Vird ekranı açılırken çağrılır.
    func virdiHazirla() {
        let bugun = gunAnahtari()
        guard virdDurumu.gun != bugun else { return }
        virdDurumu = VirdDurumu(
            virdID: virdDurumu.virdID,
            gun: bugun,
            adimIndeksi: 0,
            adimSayaci: 0,
            tamamlandi: false
        )
        kaydetGecikmeli()
    }

    /// Üzerinde bulunulan adım.
    var virdAdimi: VirdAdimi? { aktifVird.adim(virdDurumu.adimIndeksi) }

    var virdBugunTamam: Bool { virdTamamlananGunler.contains(virdGunAnahtari(virdDurumu.virdID)) }

    /// Verilen vird bugün tamamlandı mı — vird listesinde her satır için.
    func virdTamamMi(_ virdID: String) -> Bool {
        virdTamamlananGunler.contains(virdGunAnahtari(virdID))
    }

    /// Bugün virdde okunan toplam adet (tamamlanan adımlar + o anki sayaç).
    var virdOkunanToplam: Int {
        aktifVird.adimOncesiToplam(virdDurumu.adimIndeksi) + virdDurumu.adimSayaci
    }

    var virdIlerlemeOrani: Double {
        let toplam = aktifVird.toplamAdet
        guard toplam > 0 else { return 0 }
        return min(1, Double(virdOkunanToplam) / Double(toplam))
    }

    /// Vird adımını bir artırır. Sayım, adımın bağlı olduğu zikirin günlük
    /// toplamına da işlenir; böylece vird dışında tutulanlarla aynı yerde birikir.
    @discardableResult
    func virdArtir() -> VurusSonucu {
        guard let adim = virdAdimi else { return .normal }
        let yeni = virdDurumu.adimSayaci + 1
        virdDurumu.adimSayaci = yeni

        if let zikirID = adim.zikirID {
            gunlugeEkle(zikirID: zikirID, adet: 1)
        }
        kaydetGecikmeli()

        if yeni >= adim.adet { return .hedef }
        let aralik = ayarlar.dorukAraligi
        if aralik > 0, yeni % aralik == 0 { return .doruk(yeni / aralik) }
        return .normal
    }

    @discardableResult
    func virdAzalt() -> Bool {
        guard let adim = virdAdimi, virdDurumu.adimSayaci > 0 else { return false }
        virdDurumu.adimSayaci -= 1
        if let zikirID = adim.zikirID { gunlugeEkle(zikirID: zikirID, adet: -1) }
        kaydetGecikmeli()
        return true
    }

    /// Sonraki adıma geçer. Son adımdaysa virdi tamamlar.
    func virdSonraki() {
        let sonIndeks = aktifVird.adimSayisi - 1
        if virdDurumu.adimIndeksi >= sonIndeks {
            virdTamamla()
        } else {
            virdDurumu.adimIndeksi += 1
            virdDurumu.adimSayaci = 0
            kaydetGecikmeli()
        }
    }

    func virdOnceki() {
        guard virdDurumu.adimIndeksi > 0 else { return }
        virdDurumu.adimIndeksi -= 1
        virdDurumu.adimSayaci = 0
        virdDurumu.tamamlandi = false
        kaydetGecikmeli()
    }

    func virdAdimaGit(_ indeks: Int) {
        guard indeks >= 0, indeks < aktifVird.adimSayisi else { return }
        virdDurumu.adimIndeksi = indeks
        virdDurumu.adimSayaci = 0
        kaydetGecikmeli()
    }

    private func virdTamamla() {
        virdDurumu.tamamlandi = true
        virdTamamlananGunler.insert(virdGunAnahtari(virdDurumu.virdID))
        kaydetHemen()
    }

    /// Bugünkü ilerlemeyi başa alır (tamamlanan günler silinmez).
    func virdSifirla() {
        virdDurumu = VirdDurumu(
            virdID: virdDurumu.virdID,
            gun: gunAnahtari(),
            adimIndeksi: 0,
            adimSayaci: 0,
            tamamlandi: false
        )
        kaydetHemen()
    }

    /// Virdin kesintisiz tamamlandığı gün sayısı. Metnin kendi vurgusu:
    /// semere adette değil devamdadır.
    var virdSerisi: Int {
        let takvim = Calendar.current
        var gun = takvim.startOfDay(for: Date())
        if !virdTamamlananGunler.contains(virdGunAnahtari(virdDurumu.virdID, gun)) {
            guard let dun = takvim.date(byAdding: .day, value: -1, to: gun) else { return 0 }
            gun = dun
        }
        var sayi = 0
        while virdTamamlananGunler.contains(virdGunAnahtari(virdDurumu.virdID, gun)) {
            sayi += 1
            guard let onceki = takvim.date(byAdding: .day, value: -1, to: gun) else { break }
            gun = onceki
        }
        return sayi
    }

    /// Son 30 günün hangilerinde vird tamamlandı — küçük şerit için.
    func virdSonGunler(_ gunSayisi: Int = 30) -> [(tarih: Date, tamam: Bool)] {
        let takvim = Calendar.current
        let bugun = takvim.startOfDay(for: Date())
        return (0..<gunSayisi).reversed().compactMap { geri in
            guard let tarih = takvim.date(byAdding: .day, value: -geri, to: bugun) else { return nil }
            return (tarih, virdTamamlananGunler.contains(virdGunAnahtari(virdDurumu.virdID, tarih)))
        }
    }

    // MARK: - İstatistik

    static let gunBicimi: DateFormatter = {
        let bicim = DateFormatter()
        bicim.calendar = Calendar(identifier: .gregorian)
        bicim.locale = Locale(identifier: "en_US_POSIX")
        bicim.dateFormat = "yyyy-MM-dd"
        return bicim
    }()

    private func gunAnahtari(_ tarih: Date = Date()) -> String {
        Self.gunBicimi.string(from: tarih)
    }

    private func gunlugeEkle(zikirID: String, adet: Int) {
        let anahtar = gunAnahtari()
        var gun = gunlukler[anahtar] ?? [:]
        gun[zikirID] = max(0, (gun[zikirID] ?? 0) + adet)
        gunlukler[anahtar] = gun
    }

    func gunToplami(_ tarih: Date) -> Int {
        (gunlukler[gunAnahtari(tarih)] ?? [:]).values.reduce(0, +)
    }

    var bugunToplami: Int { gunToplami(Date()) }

    /// Bugün, tek bir zikir için çekilen adet.
    func bugunToplami(_ zikirID: String) -> Int {
        (gunlukler[gunAnahtari()] ?? [:])[zikirID] ?? 0
    }

    var genelToplam: Int {
        gunlukler.values.reduce(0) { $0 + $1.values.reduce(0, +) }
    }

    /// Son `gunSayisi` gün için (tarih, adet) çiftleri — eskiden yeniye.
    func sonGunler(_ gunSayisi: Int) -> [(tarih: Date, adet: Int)] {
        let takvim = Calendar.current
        let bugun = takvim.startOfDay(for: Date())
        return (0..<gunSayisi).reversed().compactMap { geri in
            guard let tarih = takvim.date(byAdding: .day, value: -geri, to: bugun) else { return nil }
            return (tarih, gunToplami(tarih))
        }
    }

    func araToplam(gunSayisi: Int) -> Int {
        sonGunler(gunSayisi).reduce(0) { $0 + $1.adet }
    }

    /// Kesintisiz zikir çekilen gün sayısı (bugün boşsa dünden geriye bakar).
    var seri: Int {
        let takvim = Calendar.current
        var gun = takvim.startOfDay(for: Date())
        if gunToplami(gun) == 0 {
            guard let dun = takvim.date(byAdding: .day, value: -1, to: gun) else { return 0 }
            gun = dun
        }
        var sayi = 0
        while gunToplami(gun) > 0 {
            sayi += 1
            guard let onceki = takvim.date(byAdding: .day, value: -1, to: gun) else { break }
            gun = onceki
        }
        return sayi
    }

    /// Zikir bazında toplam dağılım — çoktan aza.
    func dagilim(sonGunSayisi: Int? = nil) -> [(zikir: Zikir, adet: Int)] {
        var toplamlar: [String: Int] = [:]
        let anahtarlar: [String]
        if let gunSayisi = sonGunSayisi {
            anahtarlar = sonGunler(gunSayisi).map { gunAnahtari($0.tarih) }
        } else {
            anahtarlar = Array(gunlukler.keys)
        }
        for anahtar in anahtarlar {
            for (id, adet) in gunlukler[anahtar] ?? [:] {
                toplamlar[id, default: 0] += adet
            }
        }
        return toplamlar
            .compactMap { id, adet -> (Zikir, Int)? in
                guard adet > 0, let zikir = zikir(id) else { return nil }
                return (zikir, adet)
            }
            .sorted { $0.1 > $1.1 }
            .map { (zikir: $0.0, adet: $0.1) }
    }

    var enUzunSeri: Int {
        let gunler = gunlukler.filter { !$0.value.isEmpty && $0.value.values.reduce(0,+) > 0 }.keys
            .compactMap { Self.gunBicimi.date(from: $0) }
            .map { Calendar.current.startOfDay(for: $0) }
            .sorted()
        guard !gunler.isEmpty else { return 0 }
        var enUzun = 1, mevcut = 1
        for indeks in 1..<max(gunler.count, 1) {
            let fark = Calendar.current.dateComponents([.day], from: gunler[indeks - 1], to: gunler[indeks]).day ?? 0
            if fark == 1 { mevcut += 1; enUzun = max(enUzun, mevcut) }
            else if fark > 1 { mevcut = 1 }
        }
        return enUzun
    }

    /// Bütün istatistikleri siler; zikir listeleri ve ayarlar kalır.
    func istatistikleriSil() {
        gunlukler = [:]
        oturumlar = []
        sayaclar = [:]
        kaydetHemen()
    }

    // MARK: - Kalıcılık

    private func yukle() {
        yukleniyor = true
        defer { yukleniyor = false }
        guard diskeYaz, let url = dosyaURL,
              let veri = try? Data(contentsOf: url)
        else { return }

        guard let disk = try? JSONDecoder().decode(DiskVerisi.self, from: veri) else {
            // Kayıt okunamadı. Birazdan üzerine varsayılanlar yazılacağı için,
            // dosyanın kendisini bir kenara al: hata bizdeyse kullanıcının
            // verisi hiç değilse cihazda durur ve geri alınabilir.
            kurtarmaKopyasiAl(veri)
            return
        }

        uygula(disk)
    }

    /// Diskten ya da yedekten gelen kaydı olduğu gibi yerleştirir.
    private func uygula(_ disk: DiskVerisi) {
        ayarlar = disk.ayarlar
        kullaniciZikirleri = disk.kullaniciZikirleri
        sayaclar = disk.sayaclar
        gunlukler = disk.gunlukler
        oturumlar = disk.oturumlar
        gunVirdleri = disk.gunVirdleri.isEmpty ? GunZikirleri.varsayilan : disk.gunVirdleri
        favoriler = Set(disk.favoriler)
        seciliZikirID = disk.seciliZikirID
        ozelHedefler = disk.ozelHedefler
        ozelDuzenlemeler = disk.ozelDuzenlemeler
        virdDurumu = disk.virdDurumu
        virdTamamlananGunler = Set(disk.virdTamamlananGunler.map(Self.virdAnahtari))
        // Klasör katmanı kaldırıldı: eski kayıtların klasörlerindeki hedefler
        // düz listenin sonuna eklenir. Kimliğe göre tekilleştirilir ki hem
        // düz listede hem klasörde duran bir hedef iki kez görünmesin.
        hedefler = Self.birlestir(disk.hedefler, disk.hedefKlasorleri.flatMap(\.hedefler))
        hatirlaticilar = disk.hatirlaticilar
    }

    /// Eski sürümde anahtar sade "yyyy-MM-dd" idi (tek vird vardı); artık
    /// "virdID|yyyy-MM-dd". Eski kayıtları Üç Kapı'ya ait sayarak taşır.
    private static func virdAnahtari(_ kayit: String) -> String {
        kayit.contains("|") ? kayit : "vird-uc-kapi|\(kayit)"
    }

    private func anlikGoruntu() -> DiskVerisi {
        DiskVerisi(
            ayarlar: ayarlar,
            kullaniciZikirleri: kullaniciZikirleri,
            sayaclar: sayaclar,
            gunlukler: gunlukler,
            oturumlar: oturumlar,
            gunVirdleri: gunVirdleri,
            favoriler: Array(favoriler),
            seciliZikirID: seciliZikirID,
            ozelHedefler: ozelHedefler,
            ozelDuzenlemeler: ozelDuzenlemeler,
            virdDurumu: virdDurumu,
            virdTamamlananGunler: Array(virdTamamlananGunler),
            hedefler: hedefler,
            hatirlaticilar: hatirlaticilar
        )
    }

    /// Her vuruşta diske yazmamak için ~1,2 saniyelik gecikmeli kayıt.
    // MARK: - Hedefler

    /// Hedefin döneminde o zikirden kaç tane çekildi.
    ///
    /// Ayrı bir sayaç tutulmaz: zaten kaydedilen günlük toplamlar, dönemin
    /// takvim sınırları içinde toplanır. Böylece zikri nereden çekersen çek
    /// (sayaç, vird, zen, otomatik) hedefe işler.
    func donemToplami(_ zikirID: String, _ duzen: HedefDuzeni) -> Int {
        let takvim = Calendar.current
        guard let aralik = takvim.dateInterval(of: duzen.takvimBirimi, for: Date()) else { return 0 }

        var toplam = 0
        for (metin, kayit) in gunlukler {
            guard let adet = kayit[zikirID], adet > 0,
                  let gun = Self.gunBicimi.date(from: metin) else { continue }
            if aralik.contains(gun) { toplam += adet }
        }
        return toplam
    }

    /// Aynı zikir birden çok kez eklenebilir: farklı dönemler için ayrı
    /// hedefler tutulabilsin diye tekillik aranmaz ("günde 100" ve
    /// "haftada 1000" aynı anda anlamlıdır).
    func hedefEkle(zikirID: String, adet: Int, duzen: HedefDuzeni) {
        guard adet > 0 else { return }
        hedefler.append(Hedef(zikirID: zikirID, adet: adet, duzen: duzen))
        kaydetGecikmeli()
    }

    func hedefSil(_ id: UUID) {
        hedefler.removeAll { $0.id == id }
        kaydetGecikmeli()
    }

    func hedefSil(indeksler: IndexSet) {
        hedefler.remove(atOffsets: indeksler)
        kaydetGecikmeli()
    }

    /// Yalnızca adet ve dönem değişir. Zikir değiştirilemez: ilerleme o zikrin
    /// geçmiş toplamlarından okunduğu için zikri değiştirmek, sayıyı sessizce
    /// başka bir şeyin sayısı hâline getirirdi.
    func hedefGuncelle(_ id: UUID, adet: Int, duzen: HedefDuzeni) {
        guard adet > 0, let indeks = hedefler.firstIndex(where: { $0.id == id }) else { return }
        hedefler[indeks].adet = adet
        hedefler[indeks].duzen = duzen
        kaydetGecikmeli()
    }

    /// İki listeyi kimliğe göre tekilleştirerek birleştirir; sıra korunur,
    /// ilk görülen kazanır.
    private static func birlestir<T: Identifiable>(_ once: [T], _ sonra: [T]) -> [T] {
        var gorulen = Set<T.ID>()
        var sonuc: [T] = []
        for h in once + sonra where gorulen.insert(h.id).inserted {
            sonuc.append(h)
        }
        return sonuc
    }

    // MARK: - Hatırlatıcılar

    /// Bildirimlerin kendisini `Hatirlatmalar` servisi kurar; depo yalnızca
    /// listeyi tutar ve diske yazar.
    func hatirlaticiEkle(_ hatirlatici: Hatirlatici) {
        hatirlaticilar.append(hatirlatici)
        hatirlaticilar.sort { ($0.saat, $0.dakika) < ($1.saat, $1.dakika) }
        kaydetHemen()
    }

    func hatirlaticiGuncelle(_ hatirlatici: Hatirlatici) {
        guard let indeks = hatirlaticilar.firstIndex(where: { $0.id == hatirlatici.id }) else { return }
        hatirlaticilar[indeks] = hatirlatici
        hatirlaticilar.sort { ($0.saat, $0.dakika) < ($1.saat, $1.dakika) }
        kaydetHemen()
    }

    func hatirlaticiSil(_ indeksler: IndexSet) {
        hatirlaticilar.remove(atOffsets: indeksler)
        kaydetHemen()
    }

    // MARK: - Yedekleme

    /// Geri yüklemeden önce kullanıcıya gösterilen özet.
    struct YedekOzeti {
        var tarih: Date?
        var kendiZikirSayisi: Int
        var gunSayisi: Int
        var oturumSayisi: Int
        var toplamCekilen: Int
    }

    /// Bütün veriyi geçici bir dosyaya yazar ve adresini döner; paylaşım
    /// sayfası bu adresi kullanır. Biçim, uygulamanın kendi kayıt dosyasıyla
    /// birebir aynıdır — yani yedek dosyası doğrudan geri yüklenebilir.
    func yedekDosyasiOlustur() -> URL? {
        var veri = anlikGoruntu()
        veri.yedekTarihi = Date()

        let kodlayici = JSONEncoder()
        kodlayici.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let cikti = try? kodlayici.encode(veri) else { return nil }

        let bicim = DateFormatter()
        bicim.locale = Locale(identifier: "en_US_POSIX")
        bicim.dateFormat = "yyyy-MM-dd"
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Zikir-yedek-\(bicim.string(from: Date())).json")

        guard (try? cikti.write(to: url, options: .atomic)) != nil else { return nil }
        return url
    }

    /// Dosya bu uygulamanın yedeği mi, içinde ne var? Bozuk dosyada `nil`.
    func yedekOzeti(_ veri: Data) -> YedekOzeti? {
        guard let disk = try? JSONDecoder().decode(DiskVerisi.self, from: veri) else { return nil }
        let toplam = disk.gunlukler.values.reduce(0) { ara, gun in
            ara + gun.values.reduce(0, +)
        }
        return YedekOzeti(
            tarih: disk.yedekTarihi,
            kendiZikirSayisi: disk.kullaniciZikirleri.count,
            gunSayisi: disk.gunlukler.count,
            oturumSayisi: disk.oturumlar.count,
            toplamCekilen: toplam
        )
    }

    /// Yedeği uygular.
    ///
    /// - `birlestir: true` — bu cihazdaki hiçbir şey silinmez; yedekteki
    ///   eksikler üstüne eklenir. Sayılar toplanmaz, **büyük olan** alınır:
    ///   aynı yedeği iki kez yüklemek sayıyı şişirmesin diye.
    /// - `birlestir: false` — her şey yedekteki hâliyle değiştirilir.
    @discardableResult
    func yedegiUygula(_ veri: Data, birlestir: Bool) -> Bool {
        guard let disk = try? JSONDecoder().decode(DiskVerisi.self, from: veri) else { return false }

        acikOturumlariKapat()
        if birlestir {
            birlestirilen(disk)
        } else {
            uygula(disk)
        }
        kaydetHemen()
        return true
    }

    private func birlestirilen(_ disk: DiskVerisi) {
        // Kendi zikirleri: kimliğe göre eksik olanlar eklenir.
        kullaniciZikirleri = Self.birlestir(kullaniciZikirleri, disk.kullaniciZikirleri)

        // Sayaçlar ve gün kayıtları: aynı anahtarda büyük olan geçerli.
        for (id, adet) in disk.sayaclar {
            sayaclar[id] = max(sayaclar[id] ?? 0, adet)
        }
        for (gun, kayit) in disk.gunlukler {
            var birlesik = gunlukler[gun] ?? [:]
            for (id, adet) in kayit {
                birlesik[id] = max(birlesik[id] ?? 0, adet)
            }
            gunlukler[gun] = birlesik
        }

        // Oturumlar: kimliğe göre tekilleştirilir.
        oturumlar = Self.birlestir(oturumlar, disk.oturumlar)
        oturumlar.sort { $0.baslangic < $1.baslangic }

        favoriler.formUnion(disk.favoriler)
        virdTamamlananGunler.formUnion(disk.virdTamamlananGunler.map(Self.virdAnahtari))

        // Özel hedefler: bu cihazdaki tercih korunur, yedek yalnızca boşlukları doldurur.
        for (id, hedef) in disk.ozelHedefler where ozelHedefler[id] == nil {
            ozelHedefler[id] = hedef
        }
        for (id, duzenleme) in disk.ozelDuzenlemeler where ozelDuzenlemeler[id] == nil {
            ozelDuzenlemeler[id] = duzenleme
        }

        // Hedefler: kimliğe göre eksik olanlar eklenir. Yedek eski biçimdeyse
        // klasörlerindekiler de düzleştirilip katılır — yoksa eski bir yedeği
        // geri yüklemek klasör katmanını geri getirirdi.
        hedefler = Self.birlestir(hedefler, disk.hedefler + disk.hedefKlasorleri.flatMap(\.hedefler))

        // Hatırlatıcılar: kimliğe göre eksik olanlar eklenir. Bu cihazdaki
        // hatırlatmalar olduğu gibi kalır; bildirimler ekran açılınca yeniden kurulur.
        hatirlaticilar = Self.birlestir(hatirlaticilar, disk.hatirlaticilar)

        // Ayarlar, seçili zikir, günün virdleri ve bugünkü vird ilerlemesi bu
        // cihazınki kalır: birleştirme geçmişi kurtarmak içindir, tercihleri
        // devralmak için değil.
    }

    /// Çözümlenemeyen kaydın kopyası. Yalnızca en son bozuk kayıt tutulur.
    private func kurtarmaKopyasiAl(_ veri: Data) {
        guard let klasor = dosyaURL?.deletingLastPathComponent() else { return }
        let hedef = klasor.appendingPathComponent("ZikirVerisi-kurtarma.json")
        try? veri.write(to: hedef, options: .atomic)
    }

    private func kaydetGecikmeli() {
        guard diskeYaz else { return }
        kaydetGorevi?.cancel()
        let veri = anlikGoruntu()
        kaydetGorevi = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            guard !Task.isCancelled else { return }
            await self?.diskeYazVeri(veri)
        }
    }

    /// Uygulama arka plana geçerken / ekrandan çıkarken.
    func kaydetHemen() {
        guard diskeYaz else { return }
        kaydetGorevi?.cancel()
        let veri = anlikGoruntu()
        Task { await diskeYazVeri(veri) }
    }

    private func diskeYazVeri(_ veri: DiskVerisi) async {
        guard let url = dosyaURL else { return }
        await Task.detached(priority: .utility) {
            let kodlayici = JSONEncoder()
            kodlayici.outputFormatting = [.prettyPrinted, .sortedKeys]
            guard let cikti = try? kodlayici.encode(veri) else { return }
            try? cikti.write(to: url, options: .atomic)
        }.value
    }
}
