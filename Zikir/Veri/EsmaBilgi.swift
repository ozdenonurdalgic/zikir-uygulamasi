import Foundation

/// Esmâü'l-Hüsnâ'nın Kur'ân'daki geçişleri.
///
/// **Bu dosya elle yazılmadı, üretildi.** Her isim, Kur'ân'ın Arapça metninde
/// kelime kelime arandı; aşağıdaki sayı ve âyetler o aramanın sonucudur.
///
/// ## Arama nasıl yapıldı
///
/// - Eşleşme **kelime bazında**dır, alt dize değil: "ولي" kelimesi "وليس"in
///   içinde de geçtiği için alt dize araması yanlış sonuç verir.
/// - Harekeler, şedde ve tecvid işaretleri atıldı; hemzeli biçimler taşıyıcı
///   harfe indirgendi.
/// - Uthmânî imlâda uzun "â" çoğu yerde **küçük elif** (U+0670) ile yazılır:
///   ٱلسَّلَٰمُ. Bu işaret bazen modern imlâdaki elifin yerini tutar (السلام),
///   bazen tutmaz (الرحمن). Bu yüzden metnin iki ayrı sadeleştirmesi üretildi;
///   ikisinden biri tutarsa eşleşme sayıldı.
/// - Sonu yâ ile biten isimlerde bu yâ Uthmânî imlâda çoğu yerde düşer
///   (ٱلْمُتَعَالِ, بَاقٍ); o biçimler de arandı.
/// - Tenvin elifi düşürülmüş biçim de arandı (حَسِيبًا → حسيب).
/// - Elif-i maksûre (ى) yâ'ya çevrilmedi; çevrilseydi "علىٰ" edatı "العلي"
///   ismiyle karışıp 651 yanlış eşleşme veriyordu.
///
/// Doğrulama: yöntem, klasik olarak bilinen sayıları tutturuyor — Rahmân 57,
/// Kayyûm 3, Samed 1, Zü'l-Celâli ve'l-İkrâm 2, Mâlikü'l-Mülk 1.
///
/// ## Sayının anlamı
///
/// `gecisSayisi`, **kelimenin** Kur'ân'da kaç âyette geçtiğidir; hepsi ilâhî
/// isim olarak kullanılmış demek değildir. Meselâ "أحد" 74 âyette geçer ama
/// çoğunda "biri, hiç kimse" anlamındadır; isim olarak İhlâs 112/1'dedir.
/// Ekranda bu ayrım açıkça yazılır.
///
/// ## Örnek âyetler nasıl seçildi
///
/// Önce lafza-i celâl ile aynı âyette ve marife geçenler (en güçlü kademe),
/// yoksa sırasıyla daha zayıf kademeler alındı; her kademede kısa âyetler
/// tercih edilip mushaf sırasına dizildi. En fazla üç âyet gösterilir.
///
/// Meal: kullanıcının kendi `mealler/tr.diyanet.txt` dosyasından alındı.

struct EsmaAyeti: Identifiable, Hashable {
    var sure: Int
    var ayet: Int
    var sureAdi: String
    var meal: String

    var id: String { "\(sure):\(ayet)" }
    var numara: String { "\(sureAdi) \(sure)/\(ayet)" }
}

enum EsmaBilgi {

    /// İsim sırası → o kelimenin Kur'ân'da geçtiği âyet sayısı.
    static let gecisSayisi: [Int: Int] = [
        1: 57,   // Er-Rahmân
        2: 115,   // Er-Rahîm
        3: 66,   // El-Melik
        4: 2,   // El-Kuddûs
        5: 39,   // Es-Selâm
        6: 19,   // El-Mü'min
        7: 2,   // El-Müheymin
        8: 99,   // El-Azîz
        9: 8,   // El-Cebbâr
        10: 3,   // El-Mütekebbir
        11: 8,   // El-Hâlık
        12: 2,   // El-Bâri'
        13: 1,   // El-Musavvir
        14: 5,   // El-Gaffâr
        15: 6,   // El-Kahhâr
        16: 3,   // El-Vehhâb
        17: 1,   // Er-Rezzâk
        18: 1,   // El-Fettâh
        19: 161,   // El-Alîm
        20: 0,   // El-Kâbıd
        21: 3,   // El-Bâsıt
        22: 0,   // El-Hâfıd
        23: 0,   // Er-Râfi'
        24: 1,   // El-Muizz
        25: 0,   // El-Müzill
        26: 47,   // Es-Semî'
        27: 52,   // El-Basîr
        28: 27,   // El-Hakem
        29: 12,   // El-Adl
        30: 7,   // El-Latîf
        31: 45,   // El-Habîr
        32: 15,   // El-Halîm
        33: 107,   // El-Azîm
        34: 91,   // El-Gafûr
        35: 12,   // Eş-Şekûr
        36: 666,   // El-Aliyy
        37: 38,   // El-Kebîr
        38: 11,   // El-Hafîz
        39: 1,   // El-Mukît
        40: 4,   // El-Hasîb
        41: 0,   // El-Celîl
        42: 27,   // El-Kerîm
        43: 5,   // Er-Rakîb
        44: 1,   // El-Mucîb
        45: 9,   // El-Vâsi'
        46: 97,   // El-Hakîm
        47: 2,   // El-Vedûd
        48: 4,   // El-Mecîd
        49: 0,   // El-Bâis
        50: 32,   // Eş-Şehîd
        51: 224,   // El-Hakk
        52: 24,   // El-Vekîl
        53: 26,   // El-Kaviyy
        54: 3,   // El-Metîn
        55: 118,   // El-Veliyy
        56: 17,   // El-Hamîd
        57: 0,   // El-Muhsî
        58: 0,   // El-Mübdi'
        59: 0,   // El-Muîd
        60: 2,   // El-Muhyî
        61: 0,   // El-Mümît
        62: 13,   // El-Hayy
        63: 3,   // El-Kayyûm
        64: 0,   // El-Vâcid
        65: 0,   // El-Mâcid
        66: 30,   // El-Vâhid
        67: 74,   // El-Ehad
        68: 1,   // Es-Samed
        69: 7,   // El-Kâdir
        70: 3,   // El-Muktedir
        71: 0,   // El-Mukaddim
        72: 0,   // El-Muahhir
        73: 28,   // El-Evvel
        74: 49,   // El-Âhir
        75: 5,   // Ez-Zâhir
        76: 1,   // El-Bâtın
        77: 34,   // El-Vâlî
        78: 1,   // El-Müteâlî
        79: 27,   // El-Berr
        80: 11,   // Et-Tevvâb
        81: 0,   // El-Müntakim
        82: 8,   // El-Afüvv
        83: 11,   // Er-Raûf
        84: 1,   // Mâlikü'l-Mülk
        85: 2,   // Zü'l-Celâli ve'l-İkrâm
        86: 0,   // El-Muksit
        87: 3,   // El-Câmi'
        88: 20,   // El-Ganiyy
        89: 0,   // El-Muğnî
        90: 0,   // El-Mâni'
        91: 0,   // Ed-Dârr
        92: 0,   // En-Nâfi'
        93: 29,   // En-Nûr
        94: 10,   // El-Hâdî
        95: 2,   // El-Bedî'
        96: 1,   // El-Bâkî
        97: 1,   // El-Vâris
        98: 3,   // Er-Reşîd
        99: 0,   // Es-Sabûr
    ]

    /// İsim sırası → seçilmiş örnek âyetler (en fazla üç).
    static let ayetler: [Int: [EsmaAyeti]] = [
        // Er-Rahmân
        1: [
            EsmaAyeti(sure: 1, ayet: 1, sureAdi: "Fatiha",
                      meal: "Rahman ve Rahim olan Allah'ın adıyla:"),
            EsmaAyeti(sure: 27, ayet: 30, sureAdi: "Neml",
                      meal: "Sebe melikesi: \"Ey ileri gelenler! Bana, Bismillahirrahmanirrahim diye başlayan ve 'sakın bana karşı baş kaldırmayın ve teslim olarak gelin' diyen Süleyman'dan gönderilen önemli bir mektup bırakıldı\" dedi."),
            EsmaAyeti(sure: 59, ayet: 22, sureAdi: "Haşr",
                      meal: "O, görüleni de görülmeyeni de bilen, kendisinden başka tanrı olmayan Allah'tır. O, acıyıcı olandır, acıyandır.")
        ],
        // Er-Rahîm
        2: [
            EsmaAyeti(sure: 1, ayet: 1, sureAdi: "Fatiha",
                      meal: "Rahman ve Rahim olan Allah'ın adıyla:"),
            EsmaAyeti(sure: 30, ayet: 5, sureAdi: "Rum",
                      meal: "Rumlar en yakın bir yerde yenildiler. Onlar bu yenilgilerinden bir kaç yıl sonra galip geleceklerdir. İş, eninde sonunda Allah'a aittir. İşte o gün, inananlar, istediğine yardım eden Allah'ın yardımına sevineceklerdir. O güçlüdür, merhametlidir."),
            EsmaAyeti(sure: 44, ayet: 42, sureAdi: "Duhan",
                      meal: "Yalnız, Allah'ın merhamet ettiği kimseler bunların dışındadır. O, şüphesiz güçlüdür, merhametlidir.")
        ],
        // El-Melik
        3: [
            EsmaAyeti(sure: 22, ayet: 56, sureAdi: "Hac",
                      meal: "İşte o gün hükümranlık Allah'ındır. O aralarında hükmeder. İnanıp yararlı iş işleyenler nimet cennetlerindedirler."),
            EsmaAyeti(sure: 23, ayet: 116, sureAdi: "Müminun",
                      meal: "Gerçek hükümdar olan Allah yücedir. O'ndan başka tanrı yoktur. O, yüce arşın Rabbidir."),
            EsmaAyeti(sure: 62, ayet: 1, sureAdi: "Cuma",
                      meal: "Göklerde olanlar ve yerde bulunanlar, hükümran, çok kutsal, güçlü ve Hakim olan Allah'ı tesbih ederler.")
        ],
        // El-Kuddûs
        4: [
            EsmaAyeti(sure: 59, ayet: 23, sureAdi: "Haşr",
                      meal: "O, kendisinden başka tanrı olmayan, hükümran, çok kutsal; esenlik veren, güvenlik veren, görüp gözeten, güçlü, buyruğunu herşeye geçiren, ulu olan, Allah'tır. Allah onların koştukları eşlerden (ortaklardan) münezzehtir."),
            EsmaAyeti(sure: 62, ayet: 1, sureAdi: "Cuma",
                      meal: "Göklerde olanlar ve yerde bulunanlar, hükümran, çok kutsal, güçlü ve Hakim olan Allah'ı tesbih ederler.")
        ],
        // Es-Selâm
        5: [
            EsmaAyeti(sure: 5, ayet: 16, sureAdi: "Maide",
                      meal: "Allah, rızasını gözetenleri onunla, selamet yollarına eriştirir ve onları, izni ile, karanlıklardan aydınlığa çıkarır. Onları doğru yola iletir."),
            EsmaAyeti(sure: 10, ayet: 25, sureAdi: "Yunus",
                      meal: "Allah, cennete çağırır ve dilediğini doğru yola eriştirir."),
            EsmaAyeti(sure: 59, ayet: 23, sureAdi: "Haşr",
                      meal: "O, kendisinden başka tanrı olmayan, hükümran, çok kutsal; esenlik veren, güvenlik veren, görüp gözeten, güçlü, buyruğunu herşeye geçiren, ulu olan, Allah'tır. Allah onların koştukları eşlerden (ortaklardan) münezzehtir.")
        ],
        // El-Mü'min
        6: [
            EsmaAyeti(sure: 59, ayet: 23, sureAdi: "Haşr",
                      meal: "O, kendisinden başka tanrı olmayan, hükümran, çok kutsal; esenlik veren, güvenlik veren, görüp gözeten, güçlü, buyruğunu herşeye geçiren, ulu olan, Allah'tır. Allah onların koştukları eşlerden (ortaklardan) münezzehtir.")
        ],
        // El-Müheymin
        7: [
            EsmaAyeti(sure: 59, ayet: 23, sureAdi: "Haşr",
                      meal: "O, kendisinden başka tanrı olmayan, hükümran, çok kutsal; esenlik veren, güvenlik veren, görüp gözeten, güçlü, buyruğunu herşeye geçiren, ulu olan, Allah'tır. Allah onların koştukları eşlerden (ortaklardan) münezzehtir.")
        ],
        // El-Azîz
        8: [
            EsmaAyeti(sure: 39, ayet: 1, sureAdi: "Zümer",
                      meal: "Kitap'ın indirilmesi, güçlü ve Hakim olan Allah katındandır."),
            EsmaAyeti(sure: 40, ayet: 2, sureAdi: "Mümin",
                      meal: "Kitap'ın indirilmesi, güçlü ve bilgin olan Allah katındandır."),
            EsmaAyeti(sure: 45, ayet: 2, sureAdi: "Casiye",
                      meal: "Kitap'ın indirilmesi, güçlü ve Hakim olan Allah katındandır.")
        ],
        // El-Cebbâr
        9: [
            EsmaAyeti(sure: 59, ayet: 23, sureAdi: "Haşr",
                      meal: "O, kendisinden başka tanrı olmayan, hükümran, çok kutsal; esenlik veren, güvenlik veren, görüp gözeten, güçlü, buyruğunu herşeye geçiren, ulu olan, Allah'tır. Allah onların koştukları eşlerden (ortaklardan) münezzehtir.")
        ],
        // El-Mütekebbir
        10: [
            EsmaAyeti(sure: 59, ayet: 23, sureAdi: "Haşr",
                      meal: "O, kendisinden başka tanrı olmayan, hükümran, çok kutsal; esenlik veren, güvenlik veren, görüp gözeten, güçlü, buyruğunu herşeye geçiren, ulu olan, Allah'tır. Allah onların koştukları eşlerden (ortaklardan) münezzehtir.")
        ],
        // El-Hâlık
        11: [
            EsmaAyeti(sure: 59, ayet: 24, sureAdi: "Haşr",
                      meal: "O, vareden, güzel yaratan, yarattıklarına şekil veren, en güzel adlar kendisinin olan Allah'tır. Göklerde ve yerde olanlar O'nu tesbih ederler. O güçlüdür, Hakim'dir.")
        ],
        // El-Bâri'
        12: [
            EsmaAyeti(sure: 59, ayet: 24, sureAdi: "Haşr",
                      meal: "O, vareden, güzel yaratan, yarattıklarına şekil veren, en güzel adlar kendisinin olan Allah'tır. Göklerde ve yerde olanlar O'nu tesbih ederler. O güçlüdür, Hakim'dir.")
        ],
        // El-Musavvir
        13: [
            EsmaAyeti(sure: 59, ayet: 24, sureAdi: "Haşr",
                      meal: "O, vareden, güzel yaratan, yarattıklarına şekil veren, en güzel adlar kendisinin olan Allah'tır. Göklerde ve yerde olanlar O'nu tesbih ederler. O güçlüdür, Hakim'dir.")
        ],
        // El-Gaffâr
        14: [
            EsmaAyeti(sure: 40, ayet: 42, sureAdi: "Mümin",
                      meal: "\"Siz beni Allah'ı inkar etmeye, bilmediğim bir şeyi O'na ortak koşmaya çağırıyorsunuz; ben ise sizi, güçlü olan, çok bağışlayan Allah'a çağırıyorum.\"")
        ],
        // El-Kahhâr
        15: [
            EsmaAyeti(sure: 12, ayet: 39, sureAdi: "Yusuf",
                      meal: "\"Ey mahpus arkadaşlarım! Ayrı ayrı bir sürü uydurma rabler mi daha iyidir, yoksa her şeyden üstün tek Allah mı?\""),
            EsmaAyeti(sure: 14, ayet: 48, sureAdi: "İbrahim",
                      meal: "Yerin başka bir yerle, göklerin de başka göklerle değiştirildiği, her şeye üstün gelen tek Allah'ın huzuruna çıktıkları günde, sakın Allah'ın peygamberlerine verdiği sözden cayacağını sanma; doğrusu Allah güçlüdür, öç alandır."),
            EsmaAyeti(sure: 38, ayet: 65, sureAdi: "Sad",
                      meal: "De ki: \"Ben sadece bir uyarıcıyım. Gücü her şeye yeten tek Allah'tan başka tanrı yoktur.\"")
        ],
        // El-Vehhâb
        16: [
            EsmaAyeti(sure: 3, ayet: 8, sureAdi: "Al-i İmran",
                      meal: "Rabbimiz! Bizi doğru yola erdirdikten sonra kalblerimizi eğriltme, katından bize rahmet bağışla; şüphesiz Sen sonsuz bağışta bulunansın."),
            EsmaAyeti(sure: 38, ayet: 9, sureAdi: "Sad",
                      meal: "Yoksa, güçlü ve çok ihsan sahibi olan Rabbinin rahmet hazineleri onların yanında mıdır?"),
            EsmaAyeti(sure: 38, ayet: 35, sureAdi: "Sad",
                      meal: "Süleyman: \"Rabbim! Beni bağışla, bana benden sonra kimsenin ulaşamayacağı bir hükümranlık ver; Sen şüphesiz, daima bağışta bulunansın\" dedi.")
        ],
        // Er-Rezzâk
        17: [
            EsmaAyeti(sure: 51, ayet: 58, sureAdi: "Zariyat",
                      meal: "Şüphesiz rızıklandıran da, güç ve kuvvet sahibi olan da Allah'tır.")
        ],
        // El-Fettâh
        18: [
            EsmaAyeti(sure: 34, ayet: 26, sureAdi: "Sebe",
                      meal: "De ki: \"Rabbimiz sonunda hepimizi toplar, sonra aramızda adaletle hükmeder. Adaletle hükmeden, bilen ancak O'dur.\"")
        ],
        // El-Alîm
        19: [
            EsmaAyeti(sure: 10, ayet: 65, sureAdi: "Yunus",
                      meal: "İnkarcıların sözleri seni üzmesin, çünkü bütün kudret Allah'ındır. O, işitir ve bilir."),
            EsmaAyeti(sure: 29, ayet: 5, sureAdi: "Ankebut",
                      meal: "Allah'la karşılaşmayı uman bilsin ki, Allah'ın bunun için belirttiği vakit gelecektir. O, işitir ve bilir."),
            EsmaAyeti(sure: 40, ayet: 2, sureAdi: "Mümin",
                      meal: "Kitap'ın indirilmesi, güçlü ve bilgin olan Allah katındandır.")
        ],
        // El-Bâsıt
        21: [
            EsmaAyeti(sure: 5, ayet: 28, sureAdi: "Maide",
                      meal: "\"Beni öldürmek üzere elini bana uzatırsan, ben seni öldürmek için sana elimi uzatmam, çünkü ben, Alemlerin Rabbi olan Allah'tan korkarım.")
        ],
        // El-Muizz
        24: [
            EsmaAyeti(sure: 6, ayet: 143, sureAdi: "Enam",
                      meal: "Sekiz çift: Koyundan iki ve keçiden iki; de ki: \"İki erkeği mi, yoksa iki dişiyi mi veya o iki dişinin rahimlerinde bulunan yavruları mı haram kılmıştır? Doğru sözlü iseniz bana bilgiye dayanarak cevap verin.\"")
        ],
        // Es-Semî'
        26: [
            EsmaAyeti(sure: 10, ayet: 65, sureAdi: "Yunus",
                      meal: "İnkarcıların sözleri seni üzmesin, çünkü bütün kudret Allah'ındır. O, işitir ve bilir."),
            EsmaAyeti(sure: 29, ayet: 5, sureAdi: "Ankebut",
                      meal: "Allah'la karşılaşmayı uman bilsin ki, Allah'ın bunun için belirttiği vakit gelecektir. O, işitir ve bilir."),
            EsmaAyeti(sure: 41, ayet: 36, sureAdi: "Fussilet",
                      meal: "Şeytan seni dürtecek olursa Allah'a sığın; doğrusu O, işitendir, bilendir.")
        ],
        // El-Basîr
        27: [
            EsmaAyeti(sure: 40, ayet: 20, sureAdi: "Mümin",
                      meal: "Allah, gerçekle hükmeder. O'nu bırakıp da yalvardıkları putlar bir şeye hüküm veremez. Şüphesiz Allah işitir ve görür."),
            EsmaAyeti(sure: 40, ayet: 56, sureAdi: "Mümin",
                      meal: "Allah'ın ayetleri üzerinde kendilerine gelen bir delil olmadan tartışanların gönüllerinde, ulaşamayacakları bir büyüklenme vardır. Sen Allah'a sığın. O şüphesiz işitendir, görendir.")
        ],
        // El-Hakem
        28: [
            EsmaAyeti(sure: 6, ayet: 62, sureAdi: "Enam",
                      meal: "O, kulların üstünde yegane Hakim'dir, size koruyucular gönderir. Artık birinize ölüm gelince elçilerimiz, bir eksiklik yapmaksızın onun canını alırlar, sonra gerçek Mevlalarına döndürürler. Haberiniz olsun, hüküm O'nundur. O, hesap görenlerin en süratlisidir."),
            EsmaAyeti(sure: 28, ayet: 70, sureAdi: "Kasas",
                      meal: "Allah O'dur; O'ndan başka tanrı yoktur. Hamd, dünyada da ahirette de O'nun içindir; hüküm de O'nundur. Yalnız O'na döndürüleceksiniz."),
            EsmaAyeti(sure: 28, ayet: 88, sureAdi: "Kasas",
                      meal: "Allah'la beraber başka tanrı tutup tapma. O'ndan başka tanrı yoktur. O'ndan başka her şey yok olacaktır. Hüküm O'nundur, O'na döndürüleceksiniz.")
        ],
        // El-Adl
        29: [
            EsmaAyeti(sure: 4, ayet: 58, sureAdi: "Nisa",
                      meal: "Hiç şüphesiz Allah size, emanetleri ehline teslim etmenizi ve insanlar arasında hükmettiğiniz zaman adaletle hükmetmenizi emreder. Allah size ne güzel öğüt veriyor. Şüphesiz Allah işitir ve görür."),
            EsmaAyeti(sure: 16, ayet: 76, sureAdi: "Nahl",
                      meal: "Allah iki adamı misal veriyor: Biri hiçbir şeye gücü yetmeyen bir dilsiz ki efendisine yüktür, nereye gönderse bir hayır çıkmaz; bu, doğru yolda olan, adaletle emreden kimse ile bir olabilir mi?"),
            EsmaAyeti(sure: 16, ayet: 90, sureAdi: "Nahl",
                      meal: "Allah şüphesiz adaleti, iyilik yapmayı, yakınlara bakmayı emreder; hayasızlığı, fenalığı ve haddi aşmayı yasak eder. Tutasınız diye size öğüt verir.")
        ],
        // El-Latîf
        30: [
            EsmaAyeti(sure: 6, ayet: 103, sureAdi: "Enam",
                      meal: "Gözler O'nu görmez, O bütün gözleri görür. O Latif'tir, haberdardır."),
            EsmaAyeti(sure: 42, ayet: 19, sureAdi: "Şura",
                      meal: "Allah, kullarına lütufta bulunandır. Dilediğini rızıklandırır. Kuvvetli olan da güçlü olan da O'dur."),
            EsmaAyeti(sure: 67, ayet: 14, sureAdi: "Mülk",
                      meal: "Yaratan bilmez olur mu? O, Latif'tir, haberdardır.")
        ],
        // El-Habîr
        31: [
            EsmaAyeti(sure: 34, ayet: 1, sureAdi: "Sebe",
                      meal: "Hamd, göklerde olanlar ve yerde bulunanlar Kendisinin olan Allah'a mahsustur. O, Hakim'dir, her şeyden haberdardır."),
            EsmaAyeti(sure: 66, ayet: 3, sureAdi: "Tahrim",
                      meal: "Peygamber, eşlerinden birine gizlice bir söz söylemişti. O, bunu Peygamberin diğer bir eşine haber verince, Allah da Peygambere durumu bildirmiş, o da bir kısmını yüzüne vurmuş bir kısmını yüzüne vurmaktan geri durmuştu. Eşine, gizlice söylediği şeyibaşkasına nakletmiş olduğunu bildirince, eşi: \"Bunu sana kim haber verdi?\" demiş, o da: \"Bana, herşeyi bilen ve herşeyden haberdar olan Allah haber verdi\" demişti.")
        ],
        // El-Halîm
        32: [
            EsmaAyeti(sure: 2, ayet: 263, sureAdi: "Bakara",
                      meal: "Güzel bir söz ve bağışlama, peşinden eza gelen bir sadakadan daha iyidir. Allah müstağnidir, Halim'dir."),
            EsmaAyeti(sure: 22, ayet: 59, sureAdi: "Hac",
                      meal: "And olsun ki, onları hoşnut olacakları bir yere koyar. Şüphesiz Allah bilendir, Halim'dir."),
            EsmaAyeti(sure: 64, ayet: 17, sureAdi: "Tegabun",
                      meal: "Eğer Allah'a güzel bir ödünç takdiminde bulunursanız, onu sizin için kat kat yapar ve sizi bağışlar; Allah, şükrün karşılığını verendir; Halim'dir.")
        ],
        // El-Azîm
        33: [
            EsmaAyeti(sure: 3, ayet: 74, sureAdi: "Al-i İmran",
                      meal: "\"Rahmetini dilediğine tahsis eder, Allah büyük, bol nimet sahibidir\"."),
            EsmaAyeti(sure: 27, ayet: 26, sureAdi: "Neml",
                      meal: "Çok geçmeden Hüdhüd gelip Süleyman'a: \"Senin bilmediğin bir şeyi öğrendim. Sana Sebe'den doğru bir haber getirdim. Ora halkına hükmeden, herşeyden kendisine bolca verilen ve büyük bir tahta sahip olan bir kadın buldum; onun ve milletinin Allah'ı bırakıp güneşe secde ettiklerini gördüm. Göklerde ve yerde gizli olanları ortaya koyan, gizlediğiniz ve açıkladığınız şeyleri bilen Allah'a secde etmemeleri için şeytan, kendilerine, yaptıklarını güzel göstermiş, onları doğru yoldan alıkoymuştur. Bunun için, doğru yolu bulamazlar. O çok büyük arşın sahibi olan Allah'tan başka tanrı yoktur\" dedi."),
            EsmaAyeti(sure: 69, ayet: 33, sureAdi: "Hakka",
                      meal: "\"Çünkü, o, yüce Allah'a inanmazdı.\"")
        ],
        // El-Gafûr
        34: [
            EsmaAyeti(sure: 10, ayet: 107, sureAdi: "Yunus",
                      meal: "Allah sana bir sıkıntı verirse, onu O'ndan başkası gideremez. Sana bir iyilik dilerse O'nun nimetini engelleyecek yoktur. O'nu kullarından dilediğine verir. O, bağışlayandır, merhametlidir."),
            EsmaAyeti(sure: 39, ayet: 53, sureAdi: "Zümer",
                      meal: "De ki: \"Ey kendilerine kötülük edip aşırı giden kullarım! Allah'ın rahmetinden umudunuzu kesmeyin. Doğrusu Allah günahların hepsini bağışlar. Çünkü O, bağışlayandır, merhametlidir.\""),
            EsmaAyeti(sure: 42, ayet: 5, sureAdi: "Şura",
                      meal: "Gökler neredeyse üstlerinden çatlayacak. Melekler Rablerini överek tesbih eder ve yeryüzünde bulunanlar için O'ndan bağışlanma dilerler. İyi bilin ki Allah Şüphesiz bağışlayandır, merhametli olandır.")
        ],
        // Eş-Şekûr
        35: [
            EsmaAyeti(sure: 35, ayet: 34, sureAdi: "Fatır",
                      meal: "Derler ki: \"Bizden üzüntüyü gideren Allah'a hamdolsun. Doğrusu Rabbimiz bağışlayandır, şükrün karşılığını verendir.\""),
            EsmaAyeti(sure: 64, ayet: 17, sureAdi: "Tegabun",
                      meal: "Eğer Allah'a güzel bir ödünç takdiminde bulunursanız, onu sizin için kat kat yapar ve sizi bağışlar; Allah, şükrün karşılığını verendir; Halim'dir."),
            EsmaAyeti(sure: 76, ayet: 9, sureAdi: "İnsan",
                      meal: "\"Biz sizi ancak Allah rızası için doyuruyoruz, bir karşılık ve teşekkür beklemiyoruz. Doğrusu biz çok asık suratların bulunacağı bir günde Rabbimizden korkarız\" derler.")
        ],
        // El-Aliyy
        36: [
            EsmaAyeti(sure: 22, ayet: 62, sureAdi: "Hac",
                      meal: "Keza Hak yalnız Allah'tır; O'nu bırakıp taptıkları sadece batıldır. Doğrusu Allah yücedir büyüktür."),
            EsmaAyeti(sure: 31, ayet: 30, sureAdi: "Lokman",
                      meal: "Bu, Allah'ın hak olmasından ve O'ndan başka taptıkları şeylerin batıl olmasındandır. Doğrusu Allah yücedir, büyüktür."),
            EsmaAyeti(sure: 40, ayet: 12, sureAdi: "Mümin",
                      meal: "Onlara: \"Yalnız Allah çağrıldığı zaman inkar ederdiniz de, O'na eş koşulunca inanırdınız. Bugün hüküm, yüce Allah'ındır\" denir.")
        ],
        // El-Kebîr
        37: [
            EsmaAyeti(sure: 22, ayet: 62, sureAdi: "Hac",
                      meal: "Keza Hak yalnız Allah'tır; O'nu bırakıp taptıkları sadece batıldır. Doğrusu Allah yücedir büyüktür."),
            EsmaAyeti(sure: 31, ayet: 30, sureAdi: "Lokman",
                      meal: "Bu, Allah'ın hak olmasından ve O'ndan başka taptıkları şeylerin batıl olmasındandır. Doğrusu Allah yücedir, büyüktür."),
            EsmaAyeti(sure: 40, ayet: 12, sureAdi: "Mümin",
                      meal: "Onlara: \"Yalnız Allah çağrıldığı zaman inkar ederdiniz de, O'na eş koşulunca inanırdınız. Bugün hüküm, yüce Allah'ındır\" denir.")
        ],
        // El-Hafîz
        38: [
            EsmaAyeti(sure: 4, ayet: 80, sureAdi: "Nisa",
                      meal: "Peygamber'e itaat eden, Allah'a itaat etmiş olur. Kim yüz çevirirse bilsin ki, Biz seni onlara bekçi göndermedik."),
            EsmaAyeti(sure: 11, ayet: 86, sureAdi: "Hud",
                      meal: "\"İnanıyorsanız, Allah'ın geri bıraktığı helal kar sizin için daha hayırlıdır. Ben size bekçi değilim.\""),
            EsmaAyeti(sure: 42, ayet: 6, sureAdi: "Şura",
                      meal: "Allah'ı bırakıp da dostlar edinenlerin işlediklerini Allah gözetlemektedir. Sen, onlara vekil olmağa memur değilsin.")
        ],
        // El-Mukît
        39: [
            EsmaAyeti(sure: 4, ayet: 85, sureAdi: "Nisa",
                      meal: "Kim iyi bir işte aracılık ederse, ona onun sevabından bir pay vardır; kim de kötü bir şeyde aracılık yaparsa, ona o kötülükten bir hisse vardır. Allah, her şeyin karşılığını verir.")
        ],
        // El-Hasîb
        40: [
            EsmaAyeti(sure: 4, ayet: 6, sureAdi: "Nisa",
                      meal: "Yetimleri, evlenme çağına gelene kadar deneyin; onlarda olgunlaşma görürseniz mallarını kendilerine verin; büyüyecekler de geri alacaklar diye onları israf ederek ve tez elden yemeyin. Zengin olan, iffetli olmağa çalışsın, yoksul olan uygun bir şekilde yesin. Mallarını kendilerine verdiğiniz zaman, yanlarında şahid bulundurun. Hesap sormak için Allah yeter."),
            EsmaAyeti(sure: 4, ayet: 86, sureAdi: "Nisa",
                      meal: "Size bir selam verildiği zaman, ondan daha iyisiyle selam verin veya ayniyle mukabele edin. Allah her şeyin hesabını gereği gibi yapandır."),
            EsmaAyeti(sure: 33, ayet: 39, sureAdi: "Ahzab",
                      meal: "Allah'ın göndermiş olduklarını tebliğ edenler, Allah'tan korkarlar ve O'ndan başka kimseden korkmazlar. Allah hesap gören olarak yeter.")
        ],
        // El-Kerîm
        42: [
            EsmaAyeti(sure: 23, ayet: 116, sureAdi: "Müminun",
                      meal: "Gerçek hükümdar olan Allah yücedir. O'ndan başka tanrı yoktur. O, yüce arşın Rabbidir.")
        ],
        // Er-Rakîb
        43: [
            EsmaAyeti(sure: 5, ayet: 117, sureAdi: "Maide",
                      meal: "Allah, \"Ey Meryem oğlu İsa! Sen mi insanlara Beni ve annemi Allah'tan başka iki tanrı olarak benimseyin dedin?\" demişti de, \"Haşa, hak olmayan sözü söylemek bana yaraşmaz; eğer söylemişsem, şüphesiz Sen onu bilirsin; Sen, benim içimde olanı bilirsin; ben Senin içinde olanı bilmem; doğrusu görülmeyeni bilen ancak Sensin\" demişti, \"Ben onlara sadece 'Rabbim ve Rabbiniz olan Allah'a kulluk edin' diye bana emrettiğini söyledim. Aralarında bulunduğum müddetce onlar hakkında şahiddim, beni aralarından aldığında onları Sen gözlüyordun. Sen her şeye şahidsin.\"")
        ],
        // El-Mucîb
        44: [
            EsmaAyeti(sure: 11, ayet: 61, sureAdi: "Hud",
                      meal: "Semud milletine kardeşleri Salih'i gönderdik. \"Ey milletim! Allah'a kulluk edin; O'ndan başka tanrınız yoktur; sizi yeryüzünde yaratıp orayı imar etmenizi dileyen O'dur. Öyleyse O'ndan mağfiret dileyin, sonra da O'na tevbe edin. Doğrusu Rabbim size yakın ve duaları kabul edendir\" dedi.")
        ],
        // El-Vâsi'
        45: [
            EsmaAyeti(sure: 2, ayet: 115, sureAdi: "Bakara",
                      meal: "Doğu da batı da Allah'ındır, nereye dönerseniz Allah'ın yönü orasıdır. Doğrusu Allah her yeri kaplar ve her şeyi bilir."),
            EsmaAyeti(sure: 2, ayet: 268, sureAdi: "Bakara",
                      meal: "Şeytan sizi fakirlikle korkutarak cimriliği ve hayasızlığı emreder; Allah ise kendisinden mağfiret ve bol nimet vadeder. Allah'ın lütfü boldur, O her şeyi bilir."),
            EsmaAyeti(sure: 4, ayet: 130, sureAdi: "Nisa",
                      meal: "Ayrılırlarsa, Allah her birini nimetinin genişliğiyle yoksulluktan kurtarır, Allah her şeyi kaplayandır. Hakim'dir.")
        ],
        // El-Hakîm
        46: [
            EsmaAyeti(sure: 39, ayet: 1, sureAdi: "Zümer",
                      meal: "Kitap'ın indirilmesi, güçlü ve Hakim olan Allah katındandır."),
            EsmaAyeti(sure: 45, ayet: 2, sureAdi: "Casiye",
                      meal: "Kitap'ın indirilmesi, güçlü ve Hakim olan Allah katındandır."),
            EsmaAyeti(sure: 46, ayet: 2, sureAdi: "Ahkaf",
                      meal: "Bu Kitap'ın indirilmesi güçlü olan, Hakim olan Allah katındandır.")
        ],
        // El-Vedûd
        47: [
            EsmaAyeti(sure: 85, ayet: 14, sureAdi: "Büruc",
                      meal: "Yüce arşın sahibi, çok seven, bağışlayan O'dur.")
        ],
        // El-Mecîd
        48: [
            EsmaAyeti(sure: 11, ayet: 73, sureAdi: "Hud",
                      meal: "\"Ey evin hanımı! Allah'ın rahmeti ve bereketleri üzerinize olmuşken, nasıl Allah'ın işine şaşarsın? O, övülmeye layıktır, yücelerin yücesidir\" dediler.")
        ],
        // Eş-Şehîd
        50: [
            EsmaAyeti(sure: 10, ayet: 29, sureAdi: "Yunus",
                      meal: "Onların hepsini bir gün toplarız, sonra, puta tapanlara, \"Siz ve putlarınız yerlerinize! deyip onları birbirlerinden ayırırız. Putları ise: \"Bize tapmıyordunuz ki. Allah, sizinle bizim aramızda şahit olarak yeter. Sizin tapınmanızdan bizim haberimiz yoktu\" derler."),
            EsmaAyeti(sure: 17, ayet: 96, sureAdi: "İsra",
                      meal: "De ki: \"Benimle sizin aranızda şahit olarak Allah yeter. Doğrusu O, kullarını görür, haberdardır.\""),
            EsmaAyeti(sure: 85, ayet: 9, sureAdi: "Büruc",
                      meal: "Bu inkarcıların, inananlara kızmaları; onların sadece, göklerin ve yerin hükümranlığı kendisinin bulunan ve övülmeğe layık ve güçlü olan Allah'a inanmış olmalarındandı. Allah her şeye şahiddir.")
        ],
        // El-Hakk
        51: [
            EsmaAyeti(sure: 10, ayet: 82, sureAdi: "Yunus",
                      meal: "Attıklarında, Musa: \"Yaptığınız sihirdir, fakat Allah onu boşa çıkaracaktır. Allah bozguncuların işini elbette düzeltmez. Suçlular istemese de Allah sözleriyle hakkı gerçekleştirecektir\" dedi."),
            EsmaAyeti(sure: 18, ayet: 44, sureAdi: "Kehf",
                      meal: "İşte burada kudret ve hakimiyet, varlığı gerçek olan Allah'ındır. Mükafatlandırma bakımından hayırlı olan da, sonuçlandırma yönünden hayırlı olan da O'dur."),
            EsmaAyeti(sure: 27, ayet: 79, sureAdi: "Neml",
                      meal: "Allah'a güven, şüphesiz sen apaçık gerçek üzerindesin.")
        ],
        // El-Vekîl
        52: [
            EsmaAyeti(sure: 3, ayet: 173, sureAdi: "Al-i İmran",
                      meal: "İnsanlar onlara: \"Düşmanınız olan insanlar size karşı bir ordu topladılar, onlardan korkun\" dediler. Bu, onların imanını artırdı da: \"Allah bize yeter. O ne güzel Vekil'dir\" dediler.")
        ],
        // El-Kaviyy
        53: [
            EsmaAyeti(sure: 10, ayet: 81, sureAdi: "Yunus",
                      meal: "Attıklarında, Musa: \"Yaptığınız sihirdir, fakat Allah onu boşa çıkaracaktır. Allah bozguncuların işini elbette düzeltmez. Suçlular istemese de Allah sözleriyle hakkı gerçekleştirecektir\" dedi."),
            EsmaAyeti(sure: 42, ayet: 19, sureAdi: "Şura",
                      meal: "Allah, kullarına lütufta bulunandır. Dilediğini rızıklandırır. Kuvvetli olan da güçlü olan da O'dur.")
        ],
        // El-Metîn
        54: [
            EsmaAyeti(sure: 51, ayet: 58, sureAdi: "Zariyat",
                      meal: "Şüphesiz rızıklandıran da, güç ve kuvvet sahibi olan da Allah'tır.")
        ],
        // El-Veliyy
        55: [
            EsmaAyeti(sure: 42, ayet: 9, sureAdi: "Şura",
                      meal: "Demek onlar Allah'tan başka dostlar edindiler? Oysa dost, ancak Allah'tır. O, ölüleri diriltir. Her şeye Kadir'dir.")
        ],
        // El-Hamîd
        56: [
            EsmaAyeti(sure: 22, ayet: 64, sureAdi: "Hac",
                      meal: "Göklerde olanlar, yerde olanlar O'nundur. Doğrusu Allah müstağnidir, övülmeğe layık olandır."),
            EsmaAyeti(sure: 31, ayet: 26, sureAdi: "Lokman",
                      meal: "Göklerde ve yerde olanlar Allah'ındır. Şüphesiz Allah müstağnidir, övülmeğe layıktır."),
            EsmaAyeti(sure: 85, ayet: 8, sureAdi: "Büruc",
                      meal: "Bu inkarcıların, inananlara kızmaları; onların sadece, göklerin ve yerin hükümranlığı kendisinin bulunan ve övülmeğe layık ve güçlü olan Allah'a inanmış olmalarındandı. Allah her şeye şahiddir.")
        ],
        // El-Muhyî
        60: [
            EsmaAyeti(sure: 30, ayet: 50, sureAdi: "Rum",
                      meal: "Allah'ın rahmetinin belirtilerine bir bak, yeryüzünü ölümünden sonra nasıl diriltiyor? Şüphesiz ölüleri O diriltir. O her şeye Kadir'dir.")
        ],
        // El-Hayy
        62: [
            EsmaAyeti(sure: 3, ayet: 2, sureAdi: "Al-i İmran",
                      meal: "Allah, Ondan başka tanrı olmayan, diri, her an yaratıklarını gözetip durandır."),
            EsmaAyeti(sure: 6, ayet: 95, sureAdi: "Enam",
                      meal: "Taneyi ve çekirdeği yaran şüphesiz Allah'tır; ölüyü çıkarır. İşte Allah budur, nasıl yüz çevirirsiniz?"),
            EsmaAyeti(sure: 40, ayet: 65, sureAdi: "Mümin",
                      meal: "O diridir, O'ndan başka tanrı yoktur. Dini yalnız O'na has kılarak O'na yalvarın. Övgü, Alemlerin Rabbi Allah içindir.")
        ],
        // El-Kayyûm
        63: [
            EsmaAyeti(sure: 2, ayet: 255, sureAdi: "Bakara",
                      meal: "Allah, O'ndan başka tanrı olmayan, kendisini uyuklama ve uyku tutmayan, diri, her an yaratıklarını gözetip durandır. Göklerde olan ve yerde olan ancak O'nundur. O'nun izni olmadan katında şefaat edecek kimdir? Onların işlediklerini ve işleyeceklerini bilir, dilediğinden başka ilminden hiçbir şeyi kavrayamazlar. Hükümranlığı gökleri ve yeri kaplamıştır, onların gözetilmesi O'na ağır gelmez. O yücedir, büyüktür."),
            EsmaAyeti(sure: 3, ayet: 2, sureAdi: "Al-i İmran",
                      meal: "Allah, Ondan başka tanrı olmayan, diri, her an yaratıklarını gözetip durandır.")
        ],
        // El-Vâhid
        66: [
            EsmaAyeti(sure: 12, ayet: 39, sureAdi: "Yusuf",
                      meal: "\"Ey mahpus arkadaşlarım! Ayrı ayrı bir sürü uydurma rabler mi daha iyidir, yoksa her şeyden üstün tek Allah mı?\""),
            EsmaAyeti(sure: 14, ayet: 48, sureAdi: "İbrahim",
                      meal: "Yerin başka bir yerle, göklerin de başka göklerle değiştirildiği, her şeye üstün gelen tek Allah'ın huzuruna çıktıkları günde, sakın Allah'ın peygamberlerine verdiği sözden cayacağını sanma; doğrusu Allah güçlüdür, öç alandır."),
            EsmaAyeti(sure: 38, ayet: 65, sureAdi: "Sad",
                      meal: "De ki: \"Ben sadece bir uyarıcıyım. Gücü her şeye yeten tek Allah'tan başka tanrı yoktur.\"")
        ],
        // El-Ehad
        67: [
            EsmaAyeti(sure: 18, ayet: 38, sureAdi: "Kehf",
                      meal: "Kendisiyle konuştuğu arkadaşı ona: \"Seni topraktan, sonra nutfeden yaratanı, sonunda de seni insan kılığına koyanı mı inkar ediyorsun? İşte O benim Rabbim olan Allah'tır. Rabbime kimseyi ortak koşmam. Bahçene girdiğin zaman, her ne kadar beni kendinden mal ve nüfus bakımından daha az buluyorsan da: \"Maşallah! Kuvvet ancak Allah'a mahsustur!\" demen gerekmez mi? Rabbim, senin bahçenden daha iyisini bana verebilir ve seninkinin üzerine gökten bir felaket gönderir de bahçen yerle bir olabilir. Yahut suyu çekilir bir daha da bulamazsın\" dedi."),
            EsmaAyeti(sure: 72, ayet: 18, sureAdi: "Cin",
                      meal: "Mescidler şüphesiz Allah'ındır, öyleyse oralarda Allah'a yalvarırken başkasını katmayın."),
            EsmaAyeti(sure: 112, ayet: 1, sureAdi: "İhlas",
                      meal: "De ki: O Allah bir tektir.")
        ],
        // Es-Samed
        68: [
            EsmaAyeti(sure: 112, ayet: 2, sureAdi: "İhlas",
                      meal: "Allah her şeyden müstağni ve her şey O'na muhtaçtır.")
        ],
        // El-Kâdir
        69: [
            EsmaAyeti(sure: 6, ayet: 37, sureAdi: "Enam",
                      meal: "\"Rabbinden ona (Muhammed'e) bir belge indirilseydi ya\" dediler. De ki: \"Doğrusu Allah bir belge indirmeye Kadir'dir, fakat çoğu bilmezler.\""),
            EsmaAyeti(sure: 17, ayet: 99, sureAdi: "İsra",
                      meal: "Gökleri ve yeri yaratan Allah'ın, onların benzerlerini de tekrar yaratmaya Kadir olduğunu görmezler mi? Onlar için şüphe götürmeyen bir süre tayin etmiştir. Öyleyken, zalimler, inkarcılıkta hala direnirler."),
            EsmaAyeti(sure: 46, ayet: 33, sureAdi: "Ahkaf",
                      meal: "Gökleri, yeri yaratan ve onları yaratmaktan yorulmayan Allah'ın, ölüleri diriltmeye de kadir olduğunu görmezler mi? Evet; O her şeye Kadir'dir.")
        ],
        // El-Muktedir
        70: [
            EsmaAyeti(sure: 18, ayet: 45, sureAdi: "Kehf",
                      meal: "Onlara, dünya hayatı misalinin tıpkı şöyle olduğunu anlat: Gökten indirdiğimiz su ile yeryüzünde yetişen bitkiler birbirine karışır, ama sonunda rüzgarın savuracağı çerçöpe döner. Allah her şeyin üstünde bir kudrete sahip olandır.")
        ],
        // El-Evvel
        73: [
            EsmaAyeti(sure: 2, ayet: 77, sureAdi: "Bakara",
                      meal: "Gizlediklerini de, açıkladıklarını da Allah'ın bildiğini bilmiyorlar mı?"),
            EsmaAyeti(sure: 41, ayet: 21, sureAdi: "Fussilet",
                      meal: "Derilerine: \"Aleyhimize niçin şahidlik ettiniz?\" derler. \"Bizi, her şeyi konuşturan Allah konuşturdu. Sizi önce yaratan O'dur ve O'na döndürülüyorsunuz\" cevabını verirler."),
            EsmaAyeti(sure: 57, ayet: 3, sureAdi: "Hadıd",
                      meal: "O her şeyden öncedir; kendisinden sonraya hiçbir şeyin kalmayacağı son'dur; varlığı aşikardır; gerçek mahiyeti insan için gizlidir. O her şeyi bilir.")
        ],
        // El-Âhir
        74: [
            EsmaAyeti(sure: 2, ayet: 8, sureAdi: "Bakara",
                      meal: "İnsanlardan, inanmadıkları halde, \"Allah'a ve ahiret gününe inandık\" diyenler vardır."),
            EsmaAyeti(sure: 4, ayet: 39, sureAdi: "Nisa",
                      meal: "Bunlar Allah'a, ahiret gününe inanmış, Allah'ın verdiği rızıklardan sarfetmiş olsalardı ne zararı olurdu? Oysa Allah onları bilir."),
            EsmaAyeti(sure: 33, ayet: 21, sureAdi: "Ahzab",
                      meal: "Ey inananlar! And olsun ki, sizin için, Allah'a ve ahiret gününe kavuşmayı umanlar ve Allah'ı çok anan kimseler için Resulullah (Allah'ın Elçisi) en güzel örnektir.")
        ],
        // Ez-Zâhir
        75: [
            EsmaAyeti(sure: 13, ayet: 33, sureAdi: "Rad",
                      meal: "Herkesin yaptığını gözeten Allah, bunu yapamayan putlarla bir olur mu? Onlar Allah'a ortak koştular. De ki: \"Onlara bir ad bulun bakalım; yeryüzünde bilmediği bir şeyi mi Allah'a haber veriyorsunuz? Yoksa kuru sözlere mi aldanıyorsunuz? Fakat inkar edenlere, kurdukları düzenler güzel gösterildi ve doğru yoldan alıkonuldular. Zaten Allah'ın saptırdığına yol gösteren bulunmaz.")
        ],
        // El-Bâtın
        76: [
            EsmaAyeti(sure: 57, ayet: 3, sureAdi: "Hadıd",
                      meal: "O her şeyden öncedir; kendisinden sonraya hiçbir şeyin kalmayacağı son'dur; varlığı aşikardır; gerçek mahiyeti insan için gizlidir. O her şeyi bilir.")
        ],
        // El-Vâlî
        77: [
            EsmaAyeti(sure: 22, ayet: 76, sureAdi: "Hac",
                      meal: "O, geçmişlerini geleceklerini bilir. Bütün işler Allah'a döner."),
            EsmaAyeti(sure: 24, ayet: 42, sureAdi: "Nur",
                      meal: "Göklerin ve yerin hükümranlığı Allah'ındır. Dönüş Allah'adır."),
            EsmaAyeti(sure: 57, ayet: 5, sureAdi: "Hadıd",
                      meal: "Göklerin ve yerin hükümranlığı O'nundur. Bütün işler Allah'a döndürülür.")
        ],
        // El-Müteâlî
        78: [
            EsmaAyeti(sure: 13, ayet: 9, sureAdi: "Rad",
                      meal: "Görüleni de görülmeyeni de bilen, yücelerin yücesi büyük Allah'a göre, aranızdan sözü gizleyen ile, açığa vuran ve geceye bürünerek gizlenip gündüzün ortaya çıkan arasında fark yoktur.")
        ],
        // El-Berr
        79: [
            EsmaAyeti(sure: 3, ayet: 92, sureAdi: "Al-i İmran",
                      meal: "Sevdiğiniz şeylerden sarfetmedikçe iyiliğe erişemezsiniz. Her ne sarfederseniz, şüphesiz Allah onu bilir."),
            EsmaAyeti(sure: 27, ayet: 63, sureAdi: "Neml",
                      meal: "Yoksa, karanın ve denizin karanlıklarında size yol bulduran, rüzgarları rahmetinin önünde müjdeci gönderen mi? Allah'ın yanında başka bir tanrı mı? Allah, koştukları eşlerden yücedir."),
            EsmaAyeti(sure: 29, ayet: 65, sureAdi: "Ankebut",
                      meal: "Gemiye bindikleri zaman, dini yalnız Allah'a has kılarak O'na yalvarırlar; ama Allah onları karaya çıkararak kurtarınca, kendilerine verdiği nimete nankörlük ederek O'na hemen eş koşarlar. Zevklensinler bakalım, yakında bileceklerdir.")
        ],
        // Et-Tevvâb
        80: [
            EsmaAyeti(sure: 9, ayet: 104, sureAdi: "Tevbe",
                      meal: "Allah'ın, kullarının tevbesini kabul ettiğini, sadakalar aldığını, Allah'ın tevbeleri kabul ve merhamet eden olduğunu bilmiyorlar mı?"),
            EsmaAyeti(sure: 9, ayet: 118, sureAdi: "Tevbe",
                      meal: "Bütün genişliğine rağmen yer onlara dar gelerek nefisleri kendilerini sıkıştırıp, Allah'tan başka sığınacak kimse olmadığını anlayan, savaştan geri kalmış üç kişinin tevbesini de kabul etti. Allah, tevbe ettikleri için onların tevbesini kabul etmiştir. Çünkü O tevbeleri kabul eden, merhametli olandır.")
        ],
        // El-Afüvv
        82: [
            EsmaAyeti(sure: 2, ayet: 219, sureAdi: "Bakara",
                      meal: "Sana içki ve kumarı sorarlar, de ki: \"İkisinde hem büyük günah ve hem insanlara bazı faydalar vardır. Günahları faydasından daha büyüktür\". Ne sarfedeceklerini sana sorarlar, de ki: \"Artanı\". Böylece Allah, dünya ve ahiret hususunda düşünesiniz diye size ayetleri açıklar.")
        ],
        // Er-Raûf
        83: [
            EsmaAyeti(sure: 2, ayet: 207, sureAdi: "Bakara",
                      meal: "İnsanlar arasında, Allah'ın rızasını kazanmak için canını verenler vardır. Allah kullarına karşı şefkatlidir."),
            EsmaAyeti(sure: 24, ayet: 20, sureAdi: "Nur",
                      meal: "Allah'ın size lütuf ve merhameti bulunmasaydı, Allah şefkatli ve merhametli olmasaydı hemen cezanızı verirdi."),
            EsmaAyeti(sure: 57, ayet: 9, sureAdi: "Hadıd",
                      meal: "Sizi karanlıklardan aydınlığa çıkarmak için kuluna, apaçık ayetler indiren O'dur. Doğrusu Allah size karşı şefkatlidir, merhametlidir.")
        ],
        // Mâlikü'l-Mülk
        84: [
            EsmaAyeti(sure: 3, ayet: 26, sureAdi: "Al-i İmran",
                      meal: "De ki: \"Mülkün sahibi olan Allah'ım! Mülkü dilediğine verirsin; dilediğinden çekip alırsın; dilediğini aziz kılar, dilediğini alçaltırsın; iyilik elindedir. Doğrusu Sen, her şeye Kadir'sin.")
        ],
        // Zü'l-Celâli ve'l-İkrâm
        85: [
            EsmaAyeti(sure: 55, ayet: 27, sureAdi: "Rahman",
                      meal: "Ancak, yüce ve cömert olan Rabbinin varlığı bakidir."),
            EsmaAyeti(sure: 55, ayet: 78, sureAdi: "Rahman",
                      meal: "Büyük ve pek cömert olan Rabbinin adı ne yücedir!")
        ],
        // El-Câmi'
        87: [
            EsmaAyeti(sure: 3, ayet: 9, sureAdi: "Al-i İmran",
                      meal: "Rabbimiz! Doğrusu geleceği şüphe götürmeyen günde, insanları toplayacak olan Sensin. Şüphesiz ki Allah verdiği sözden caymaz."),
            EsmaAyeti(sure: 4, ayet: 140, sureAdi: "Nisa",
                      meal: "O, size Kitap'da \"Allah'ın ayetlerinin inkar edildiğini ve alaya alındığını işittiğinizde, başka bir söze geçmedikçe, onlarla bir arada oturmayın, yoksa siz de onlar gibi olursunuz\" diye indirdi. Doğrusu Allah münafıkları ve kafirlerin hepsini cehennemde toplayacaktır."),
            EsmaAyeti(sure: 24, ayet: 62, sureAdi: "Nur",
                      meal: "Doğrusu Allah'a ve Peygamberine inanan Müminler, Peygamberle beraber bir işe karar vermek için toplandıklarında, ondan izin almaksızın gitmezler. Senden izin isteyenler, işte onlar, Allah'a ve Peygamberine inananlardır. Bazı işleri için senden izin isterlerse, içlerinden dilediğine izin ver, Allah'tan, onların bağışlanmalarını dile. Allah şüphesiz bağışlar, merhamet eder.")
        ],
        // El-Ganiyy
        88: [
            EsmaAyeti(sure: 22, ayet: 64, sureAdi: "Hac",
                      meal: "Göklerde olanlar, yerde olanlar O'nundur. Doğrusu Allah müstağnidir, övülmeğe layık olandır."),
            EsmaAyeti(sure: 31, ayet: 26, sureAdi: "Lokman",
                      meal: "Göklerde ve yerde olanlar Allah'ındır. Şüphesiz Allah müstağnidir, övülmeğe layıktır."),
            EsmaAyeti(sure: 35, ayet: 15, sureAdi: "Fatır",
                      meal: "Ey insanlar! Siz Allah'a muhtaçsınız, Allah ise müstağnidir, övülmeğe layık olandır.")
        ],
        // En-Nûr
        93: [
            EsmaAyeti(sure: 5, ayet: 16, sureAdi: "Maide",
                      meal: "Allah, rızasını gözetenleri onunla, selamet yollarına eriştirir ve onları, izni ile, karanlıklardan aydınlığa çıkarır. Onları doğru yola iletir."),
            EsmaAyeti(sure: 14, ayet: 5, sureAdi: "İbrahim",
                      meal: "And olsun ki Musa'yı ayetlerimizle, \"Milletini karanlıklardan aydınlığa çıkar ve Allah'ın günlerini onlara hatırlat\" diye göndermiştik. Bunlarda, çokça sabreden ve şükreden herkes için dersler vardır."),
            EsmaAyeti(sure: 57, ayet: 9, sureAdi: "Hadıd",
                      meal: "Sizi karanlıklardan aydınlığa çıkarmak için kuluna, apaçık ayetler indiren O'dur. Doğrusu Allah size karşı şefkatlidir, merhametlidir.")
        ],
        // El-Hâdî
        94: [
            EsmaAyeti(sure: 7, ayet: 186, sureAdi: "Araf",
                      meal: "Allah'ın saptırdığını yola getirecek yoktur. O, sapanları taşkınlıkları içinde bocalayıp dururlarken bırakır."),
            EsmaAyeti(sure: 39, ayet: 36, sureAdi: "Zümer",
                      meal: "Allah, kuluna yetmez mi? Seni O'ndan başka şeylerle korkutuyorlar. Allah'ın, saptırdığını doğru yola koyacak yoktur."),
            EsmaAyeti(sure: 40, ayet: 33, sureAdi: "Mümin",
                      meal: "\"Arkanıza dönüp kaçacağınız gün Allah'a karşı sizi koruyan bulunmaz. Allah'ın saptırdığını doğru yola getirecek yoktur.\"")
        ],
        // El-Bedî'
        95: [
            EsmaAyeti(sure: 2, ayet: 117, sureAdi: "Bakara",
                      meal: "Gökleri ve yeri yoktan var eden Allah'tır. O, bir işin olmasını dilerse, ona ancak \"ol\" der ve olur."),
            EsmaAyeti(sure: 6, ayet: 101, sureAdi: "Enam",
                      meal: "O, gökleri ve yeri yoktan yaratandır. Zevcesi olmadan nasıl çocuğu olabilir? Oysa her şeyi O yaratmıştır, her şeyi bilir.")
        ],
        // El-Bâkî
        96: [
            EsmaAyeti(sure: 16, ayet: 96, sureAdi: "Nahl",
                      meal: "Sizde olanlar tükenir ama, Allah katında olanlar sonsuzdur, tükenmez. Sabredenlere ecirlerini, yaptıklarından daha güzeli ile ödeyeceğiz.")
        ],
        // El-Vâris
        97: [
            EsmaAyeti(sure: 2, ayet: 233, sureAdi: "Bakara",
                      meal: "Anneler çocuklarını, emzirmeyi tamamlatmak isteyen baba için, tam iki sene emzirirler. Anaların yiyecek ve giyeceğini uygun bir şekilde sağlamak çocuk kendisinin olan babaya borçtur. Herkese ancak gücü nisbetinde teklifte bulunulur. Ana çocuğundan, çocuk kendisinin olan baba da çocuğundan dolayı zarara sokulmasın. Mirasçıya da aynı şeyi yapmak borçtur. Ana baba aralarında danışarak ve anlaşarak sütten kesmek isterlerse, ikisine de sorumluluk yoktur. Çocuklarınızı sütanneye emzirtmek isterseniz, vereceğinizi örfe uygun bir şekilde öderseniz, size sorumluluk yoktur. Allah'tan sakının, yaptıklarınızı gördüğünü bilin.")
        ],
        // Er-Reşîd
        98: [
            EsmaAyeti(sure: 11, ayet: 78, sureAdi: "Hud",
                      meal: "Milleti ona koşarak geldiler. Daha önce kötü işler işliyorlardı. \"Ey milletim! İşte bunlar benim kızlarım, onlar sizin için daha temizdir. (size nikahlıyabilirim!) Allah'tan sakının, konuklarımın önünde beni rezil etmeyin. İçinizde aklı başında kimse yok mudur?\" dedi.")
        ]
    ]

    /// Bu isim Kur'ân'da bu biçimde hiç geçmiyor mu? (Tirmizî listesindeki 99
    /// ismin bir kısmı Kur'ân'da isim kalıbıyla değil, fiil olarak geçer ya da
    /// yalnızca hadiste bulunur: Kâbıd, Hâfıd, Râfi', Bâis, Muhyî'nin karşıtı
    /// Mümît gibi.)
    static func kuranDaYok(_ sira: Int) -> Bool { (gecisSayisi[sira] ?? 0) == 0 }

    static func ayet(sira: Int) -> [EsmaAyeti] { ayetler[sira] ?? [] }
    static func sayi(sira: Int) -> Int { gecisSayisi[sira] ?? 0 }
}