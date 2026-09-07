import Foundation

// MARK: - Adım

/// Virdin tek bir adımı.
///
/// Adım kendi metnini taşır — çünkü vird içinde isim "Yâ Bâis" diye çağrılır,
/// esmâ listesindeki "El-Bâis" yazımıyla değil. `zikirID` yalnızca **istatistik
/// bağıdır**: çekilen adet o zikirin günlük toplamına işlenir, böylece vird
/// dışında tutulan sayılarla aynı yerde birikir.
struct VirdAdimi: Identifiable, Codable, Hashable {
    var id: String
    var arapca: String
    var okunus: String
    var anlam: String
    var adet: Int
    var kaynak: String = ""
    /// Adımın altında görünen kısa açıklama (neden bu isim, ne için).
    var not: String = ""
    /// İstatistiklerin işleneceği zikir kimliği.
    var zikirID: String? = nil
}

// MARK: - Bölüm (kapı)

struct VirdBolumu: Identifiable, Codable, Hashable {
    var id: String
    var baslik: String
    var altBaslik: String
    var aciklama: String
    var simge: String
    var adimlar: [VirdAdimi]

    var toplamAdet: Int { adimlar.reduce(0) { $0 + $1.adet } }
}

// MARK: - Vird

struct Vird: Identifiable, Codable, Hashable {
    var id: String
    var baslik: String
    var ozet: String
    var bolumler: [VirdBolumu]
    /// Neden cemâlî ağırlıklı — celâlî isimlerin yüksek adetle çekilmesi uyarısı.
    var olcuNotu: String
    /// Hangi vakitte.
    var vakitNotu: String
    /// Adet değil devam.
    var devamNotu: String

    /// Bütün adımlar, bölüm sırasıyla düz liste hâlinde.
    var adimlar: [VirdAdimi] { bolumler.flatMap(\.adimlar) }

    var adimSayisi: Int { adimlar.count }
    var toplamAdet: Int { bolumler.reduce(0) { $0 + $1.toplamAdet } }

    /// Verilen düz adım indeksinin hangi bölüme düştüğü.
    func bolum(adimIndeksi: Int) -> VirdBolumu? {
        var kalan = adimIndeksi
        for bolum in bolumler {
            if kalan < bolum.adimlar.count { return bolum }
            kalan -= bolum.adimlar.count
        }
        return nil
    }

    /// Adımın kendi bölümü içindeki sırası (1'den başlar).
    func bolumIciSira(adimIndeksi: Int) -> Int {
        var kalan = adimIndeksi
        for bolum in bolumler {
            if kalan < bolum.adimlar.count { return kalan + 1 }
            kalan -= bolum.adimlar.count
        }
        return 1
    }

    func adim(_ indeks: Int) -> VirdAdimi? {
        guard indeks >= 0, indeks < adimlar.count else { return nil }
        return adimlar[indeks]
    }

    /// Bu adıma gelene kadar okunması gereken toplam adet — ilerleme çubuğu için.
    func adimOncesiToplam(_ indeks: Int) -> Int {
        adimlar.prefix(max(0, indeks)).reduce(0) { $0 + $1.adet }
    }
}

// MARK: - İlerleme durumu

/// Kullanıcının virddeki yeri. Gün değişince sıfırlanır.
struct VirdDurumu: Codable, Equatable {
    var virdID: String = "vird-uc-kapi"
    /// "yyyy-MM-dd" — hangi güne ait ilerleme.
    var gun: String = ""
    var adimIndeksi: Int = 0
    var adimSayaci: Int = 0
    var tamamlandi: Bool = false

    static let bos = VirdDurumu()
}
