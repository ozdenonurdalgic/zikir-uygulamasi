import Foundation

/// Esmâü'l-Hüsnâ — Tirmizî'nin (Deavât 82) naklettiği meşhur 99 isim listesi.
///
/// Her ismin hedef sayısı, harf-i tarifsiz kök üzerinden hesaplanan
/// **ebced-i kebîr** değeridir; gelenekte "ismin ebcedi kadar zikir" olarak
/// bilinen uygulamadır. Sayaç ekranından 33 / 100 / serbest hedefe geçilebilir.
enum EsmaulHusna {

    /// (Arapça, okunuş, anlam)
    static let ham: [(String, String, String)] = [
        ("الرحمن",  "Er-Rahmân",  "Dünyada bütün yarattıklarına merhamet eden"),
        ("الرحيم",  "Er-Rahîm",   "Âhirette yalnız mü'minlere merhamet eden"),
        ("الملك",   "El-Melik",   "Mülkün gerçek ve tek sahibi"),
        ("القدوس",  "El-Kuddûs",  "Her türlü eksiklikten ve kusurdan uzak olan"),
        ("السلام",  "Es-Selâm",   "Esenlik veren, kullarını selâmete çıkaran"),
        ("المؤمن",  "El-Mü'min",  "Güven veren, verdiği sözde emin olan"),
        ("المهيمن", "El-Müheymin", "Her şeyi gözetip koruyan"),
        ("العزيز",  "El-Azîz",    "Yenilmeyen, mutlak üstünlük sahibi"),
        ("الجبار",  "El-Cebbâr",  "Dilediğini yaptıran, kırılanı onaran"),
        ("المتكبر", "El-Mütekebbir", "Büyüklükte eşi ve benzeri olmayan"),
        ("الخالق",  "El-Hâlık",   "Yoktan yaratan, takdir eden"),
        ("البارئ",  "El-Bâri'",   "Örneksiz, uyum içinde var eden"),
        ("المصور",  "El-Musavvir", "Her şeye ayrı bir şekil ve suret veren"),
        ("الغفار",  "El-Gaffâr",  "Günahları örten, tekrar tekrar bağışlayan"),
        ("القهار",  "El-Kahhâr",  "Her şeye mutlak galip gelen"),
        ("الوهاب",  "El-Vehhâb",  "Karşılıksız ve bol bol veren"),
        ("الرزاق",  "Er-Rezzâk",  "Bütün canlıların rızkını veren"),
        ("الفتاح",  "El-Fettâh",  "Kapalı olanı açan, hayır kapılarını aralayan"),
        ("العليم",  "El-Alîm",    "Gizli açık her şeyi bilen"),
        ("القابض",  "El-Kâbıd",   "Dilediğine daraltan, ruhları alan"),
        ("الباسط",  "El-Bâsıt",   "Dilediğine genişlik ve bolluk veren"),
        ("الخافض",  "El-Hâfıd",   "Hak edeni alçaltan"),
        ("الرافع",  "Er-Râfi'",   "Dilediğini yükselten, şeref veren"),
        ("المعز",   "El-Muizz",   "İzzet ve şeref veren"),
        ("المذل",   "El-Müzill",  "Hak edeni zillete düşüren"),
        ("السميع",  "Es-Semî'",   "Her şeyi hakkıyla işiten"),
        ("البصير",  "El-Basîr",   "Her şeyi hakkıyla gören"),
        ("الحكم",   "El-Hakem",   "Son hükmü veren, hakkı yerine getiren"),
        ("العدل",   "El-Adl",     "Mutlak adalet sahibi"),
        ("اللطيف",  "El-Latîf",   "En ince işleri bilen, kullarına lütfeden"),
        ("الخبير",  "El-Habîr",   "Her şeyin iç yüzünden haberdar olan"),
        ("الحليم",  "El-Halîm",   "Cezada acele etmeyen, yumuşak davranan"),
        ("العظيم",  "El-Azîm",    "Azamet ve ululuk sahibi"),
        ("الغفور",  "El-Gafûr",   "Mağfireti çok bol olan"),
        ("الشكور",  "Eş-Şekûr",   "Az amele çok mükâfat veren"),
        ("العلي",   "El-Aliyy",   "Yüceler yücesi"),
        ("الكبير",  "El-Kebîr",   "Büyüklüğünün sınırı olmayan"),
        ("الحفيظ",  "El-Hafîz",   "Koruyup gözeten, hiçbir şeyi unutmayan"),
        ("المقيت",  "El-Mukît",   "Bedenlerin ve ruhların gıdasını veren"),
        ("الحسيب",  "El-Hasîb",   "Kullarını hesaba çeken, kendisi kâfi olan"),
        ("الجليل",  "El-Celîl",   "Celâl ve azamet sahibi"),
        ("الكريم",  "El-Kerîm",   "Cömertliğin ve keremin kaynağı"),
        ("الرقيب",  "Er-Rakîb",   "Her an her şeyi gözetleyen"),
        ("المجيب",  "El-Mucîb",   "Kendisine yönelenin duasına karşılık veren"),
        ("الواسع",  "El-Vâsi'",   "İlmi, rahmeti ve ihsanı geniş olan"),
        ("الحكيم",  "El-Hakîm",   "Her işi hikmetli, her hükmü yerinde olan"),
        ("الودود",  "El-Vedûd",   "Kullarını çok seven, sevilmeye lâyık olan"),
        ("المجيد",  "El-Mecîd",   "Şanı ve şerefi yüce"),
        ("الباعث",  "El-Bâis",    "Ölüleri dirilten, peygamber gönderen"),
        ("الشهيد",  "Eş-Şehîd",   "Her şeye şahit olan"),
        ("الحق",    "El-Hakk",    "Varlığı hiç değişmeden duran, gerçeğin ta kendisi"),
        ("الوكيل",  "El-Vekîl",   "Kendisine tevekkül edenin işini üstlenen"),
        ("القوي",   "El-Kaviyy",  "Kudreti sonsuz, hiç zayıflamayan"),
        ("المتين",  "El-Metîn",   "Çok sağlam, kuvveti sarsılmayan"),
        ("الولي",   "El-Veliyy",  "Mü'minlerin dostu ve yardımcısı"),
        ("الحميد",  "El-Hamîd",   "Her hâlükârda övgüye lâyık olan"),
        ("المحصي",  "El-Muhsî",   "Her şeyi tek tek bilen ve sayan"),
        ("المبدئ",  "El-Mübdi'",  "Her şeyi ilk defa yaratan"),
        ("المعيد",  "El-Muîd",    "Yarattığını yok edip tekrar dirilten"),
        ("المحيي",  "El-Muhyî",   "Can veren, dirilten"),
        ("المميت",  "El-Mümît",   "Ölümü yaratan"),
        ("الحي",    "El-Hayy",    "Ezelî ve ebedî diri olan"),
        ("القيوم",  "El-Kayyûm",  "Kendi varlığı kendindendir, her şeyi ayakta tutan"),
        ("الواجد",  "El-Vâcid",   "Dilediğini bulan, hiçbir şeye muhtaç olmayan"),
        ("الماجد",  "El-Mâcid",   "Şanı büyük, keremi bol"),
        ("الواحد",  "El-Vâhid",   "Zâtında, sıfatlarında tek olan"),
        ("الأحد",   "El-Ehad",    "Bölünmeyen, eşsiz ve tek"),
        ("الصمد",   "Es-Samed",   "Hiçbir şeye muhtaç olmayan, her şeyin muhtaç olduğu"),
        ("القادر",  "El-Kâdir",   "Dilediğine gücü yeten"),
        ("المقتدر", "El-Muktedir", "Kudreti her şeye nüfuz eden"),
        ("المقدم",  "El-Mukaddim", "Dilediğini öne geçiren"),
        ("المؤخر",  "El-Muahhir", "Dilediğini geri bırakan"),
        ("الأول",   "El-Evvel",   "Başlangıcı olmayan ilk"),
        ("الآخر",   "El-Âhir",    "Sonu olmayan son"),
        ("الظاهر",  "Ez-Zâhir",   "Varlığı delilleriyle apaçık olan"),
        ("الباطن",  "El-Bâtın",   "Zâtının hakikati akılla kavranamayan"),
        ("الوالي",  "El-Vâlî",    "Kâinatı tedbir ve idare eden"),
        ("المتعالي", "El-Müteâlî", "Aklın alabileceği her şeyden yüce"),
        ("البر",    "El-Berr",    "İyiliği ve ihsanı bol olan"),
        ("التواب",  "Et-Tevvâb",  "Tövbeleri kabul eden"),
        ("المنتقم", "El-Müntakim", "Suçluları hak ettiği şekilde cezalandıran"),
        ("العفو",   "El-Afüvv",   "Affı çok, günahları silip yok eden"),
        ("الرءوف",  "Er-Raûf",    "Çok şefkatli, çok merhametli"),
        ("مالك الملك", "Mâlikü'l-Mülk", "Mülkün ebedî ve gerçek sahibi"),
        ("ذو الجلال والإكرام", "Zü'l-Celâli ve'l-İkrâm", "Celâl, azamet ve ikram sahibi"),
        ("المقسط",  "El-Muksit",  "Bütün işlerini denk ve adaletli yapan"),
        ("الجامع",  "El-Câmi'",   "Dilediğini dilediği zaman bir araya toplayan"),
        ("الغني",   "El-Ganiyy",  "Hiçbir şeye muhtaç olmayan, zengin"),
        ("المغني",  "El-Muğnî",   "Dilediğini zengin kılan"),
        ("المانع",  "El-Mâni'",   "Dilemediği şeyin olmasına engel olan"),
        ("الضار",   "Ed-Dârr",    "Elem ve zararı yaratan"),
        ("النافع",  "En-Nâfi'",   "Fayda ve hayrı yaratan"),
        ("النور",   "En-Nûr",     "Nurlandıran, kalpleri ve âlemleri aydınlatan"),
        ("الهادي",  "El-Hâdî",    "Hidayet veren, doğru yola ileten"),
        ("البديع",  "El-Bedî'",   "Örneksiz, eşsiz güzellikte yaratan"),
        ("الباقي",  "El-Bâkî",    "Varlığının sonu olmayan"),
        ("الوارث",  "El-Vâris",   "Her şeyin gerçek ve son sahibi"),
        ("الرشيد",  "Er-Reşîd",   "Bütün işleri isabetli, doğru yolu gösteren"),
        ("الصبور",  "Es-Sabûr",   "Çok sabırlı, cezada acele etmeyen")
    ]

    /// 99 ismin `Zikir` karşılıkları. Hedef = ismin ebced-i kebîr değeri.
    static let hepsi: [Zikir] = ham.enumerated().map { indeks, kayit in
        let sira = indeks + 1
        return Zikir(
            id: String(format: "esma-%02d", sira),
            arapca: kayit.0,
            okunus: kayit.1,
            anlam: kayit.2,
            hedef: Ebced.kokKebir(kayit.0),
            kategori: .esma,
            kaynak: "Tirmizî, Deavât 82",
            esmaSirasi: sira
        )
    }

    static func esma(sira: Int) -> Zikir? {
        guard sira >= 1, sira <= hepsi.count else { return nil }
        return hepsi[sira - 1]
    }
}
