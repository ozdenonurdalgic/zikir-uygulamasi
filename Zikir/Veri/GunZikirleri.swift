import Foundation

/// Haftanın günlerine göre vird listesi.
///
/// İki farklı türde içerik barındırır ve uygulama bunları ayırt ederek gösterir:
///
/// 1. **Kaynağı belli olanlar.** Pazartesi–Perşembe'de istiğfar ve salavâtın öne
///    çıkması ("Ameller pazartesi ve perşembe günleri arz olunur" — Müslim, Birr 36)
///    ve Cuma günü salavâtın çoğaltılması (Ebû Dâvûd, Salât 201) gibi.
///
/// 2. **Gelenekte nakledilen esmâ tertibi.** Bu tablonun kaynaklarda tek bir
///    mutabık dizilişi yoktur; farklı silsileler farklı isimler verir. Bu yüzden
///    varsayılan olarak sunulur ama **tamamen düzenlenebilir**: kullanıcı her gün
///    için istediği zikri ekleyip çıkarabilir.
enum GunZikirleri {

    /// Uygulamanın ilk açılışında yüklenen varsayılan tablo.
    /// `gun` değerleri `Calendar.component(.weekday,)` ile aynıdır: 1 = Pazar.
    static let varsayilan: [GunVirdi] = [
        GunVirdi(
            gun: 1,
            zikirIDleri: ["temel-lafza-celal", "esma-93", "temel-tesbih-hamd"],
            not: "Gelenekte Pazar gününe lafza-i celâl ve Nûr ismi nispet edilir. Kaynak birliği yoktur; dilediğin gibi değiştirebilirsin."
        ),
        GunVirdi(
            gun: 2,
            zikirIDleri: ["temel-istigfar", "temel-salavat", "esma-47"],
            not: "«Ameller pazartesi ve perşembe günleri Allah'a arz olunur» (Müslim, Birr 36). Bu iki günde istiğfar ve salavât öne çıkar."
        ),
        GunVirdi(
            gun: 3,
            zikirIDleri: ["esma-53", "esma-15", "temel-havkale"],
            not: "Gelenekte Salı gününe Kaviyy ve Kahhâr isimleri nispet edilir. Kaynak birliği yoktur; dilediğin gibi değiştirebilirsin."
        ),
        GunVirdi(
            gun: 4,
            zikirIDleri: ["esma-19", "esma-18", "temel-hasbunallah"],
            not: "Gelenekte Çarşamba gününe Alîm ve Fettâh isimleri nispet edilir. Kaynak birliği yoktur; dilediğin gibi değiştirebilirsin."
        ),
        GunVirdi(
            gun: 5,
            zikirIDleri: ["temel-istigfar", "temel-salavat", "esma-34"],
            not: "«Ameller pazartesi ve perşembe günleri Allah'a arz olunur» (Müslim, Birr 36). Perşembe orucu ve bol istiğfar bu güne mahsus sünnetlerdendir."
        ),
        GunVirdi(
            gun: 6,
            zikirIDleri: ["temel-salavat", "esma-01", "temel-tevhid-tam"],
            not: "«Cuma günü bana çokça salavât getirin» (Ebû Dâvûd, Salât 201; Nesâî, Cum'a 5). Kehf sûresini okumak da bu güne mahsus sünnetlerdendir."
        ),
        GunVirdi(
            gun: 7,
            zikirIDleri: ["esma-99", "esma-30", "temel-tesbih-azim"],
            not: "Gelenekte Cumartesi gününe Sabûr ve Latîf isimleri nispet edilir. Kaynak birliği yoktur; dilediğin gibi değiştirebilirsin."
        )
    ]

    /// Gün ekranının başında gösterilen uyarı.
    static let genelNot = """
    Aşağıdaki tertip, tasavvuf geleneğinde yaygın olarak nakledilir; \
    farklı kaynaklarda farklı diziliş görülür ve farz ya da sünnet hükmünde değildir. \
    Kaynağı âyet veya hadise dayanan uygulamalar ayrıca işaretlenmiştir. \
    Her günün listesini kendine göre düzenleyebilirsin.
    """

    /// Bugünün virdi.
    static func bugun(_ tarih: Date = Date(), takvim: Calendar = .current) -> Int {
        takvim.component(.weekday, from: tarih)
    }
}
