import Foundation

/// Yerleşik vird programları.
///
/// Vird, tek tek zikirlerden farklı olarak **sıralı** bir programdır: açılışı,
/// bölümleri ve kapanışı vardır; adımlar belirli adetlerle art arda okunur.
enum Virdler {

    /// Virdde geçen ve zikir listesinde karşılığı olmayan isimler. Listeye de
    /// eklenir ki tek başına da çekilebilsinler ve istatistikleri tutulsun.
    static let zikirler: [Zikir] = [
        Zikir(
            id: "vird-hayy-kayyum",
            arapca: "يَا حَيُّ يَا قَيُّومُ",
            okunus: "Yâ Hayyu yâ Kayyûm",
            anlam: "Ey ezelî diri, ey her şeyi ayakta tutan!",
            hedef: 100,
            kategori: .temel,
            kaynak: "Tirmizî, Deavât 64",
            etiket: "İsm-i a'zam",
            icsellestirme: "Ertelemeye başladığını fark ettiğin an çek — Kayyûm kıyâm kökünden gelir, seni de harekete geçirmesini iste."
        ),
        Zikir(
            id: "vird-kaviyy-metin",
            arapca: "يَا قَوِيُّ يَا مَتِينُ",
            okunus: "Yâ Kaviyyu yâ Metîn",
            anlam: "Ey kuvveti sonsuz, ey sarsılmaz sağlam!",
            hedef: 33,
            kategori: .temel,
            kaynak: "",
            etiket: "Kuvvet ve sebat",
            icsellestirme: "Gevşediğini, dağıldığını hissettiğin an çek — Metîn sağlamlığı, Kaviyy gücü verir; ikisi birbirini tamamlar."
        ),
        Zikir(
            id: "vird-acz-kesel",
            arapca: "اَللّٰهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ",
            okunus: "Allâhümme innî eûzü bike mine'l-aczi ve'l-kesel",
            anlam: "Allah'ım! Acizlikten ve tembellikten sana sığınırım.",
            hedef: 7,
            kategori: .temel,
            kaynak: "Buhârî, Deavât 38; Müslim, Zikir 50",
            etiket: "Tembellikten sığınma",
            icsellestirme: "Ertelediğin bir işi düşünerek söyle — aczi (yapamamak) ile keseli (yapmak istememek) ayrı ayrı düşün, ikisi farklı hastalıktır."
        ),
        Zikir(
            id: "vird-fettah-alim",
            arapca: "يَا فَتَّاحُ يَا عَلِيمُ",
            okunus: "Yâ Fettâhu yâ Alîm",
            anlam: "Ey kapalı olanı açan, ey her şeyi bilen!",
            hedef: 100,
            kategori: .temel,
            kaynak: "",
            etiket: "Açılış ve kavrayış",
            icsellestirme: "Kapalı, çözümsüz görünen bir konuyu zihninde tutarak çek — Fettâh açar, Alîm neyin doğru olduğunu zaten bilir."
        ),
        Zikir(
            id: "vird-latif-habir",
            arapca: "يَا لَطِيفُ يَا خَبِيرُ",
            okunus: "Yâ Latîfu yâ Habîr",
            anlam: "Ey en ince işleri bilen, ey her şeyden haberdar olan!",
            hedef: 33,
            kategori: .temel,
            kaynak: "",
            etiket: "",
            icsellestirme: "Gözden kaçırdığın ince bir ayrıntıyı düşünerek çek — Latîf inceyi görür, Habîr iç yüzü bilir."
        ),
        Zikir(
            id: "vird-zidni-ilma",
            arapca: "رَبِّ زِدْنِي عِلْمًا",
            okunus: "Rabbi zidnî ilmâ",
            anlam: "Rabbim! İlmimi artır.",
            hedef: 7,
            kategori: .temel,
            kaynak: "Tâhâ 20/114",
            etiket: "",
            icsellestirme: "Öğrenmekte olduğun bir şeyi düşünerek söyle — bu kısa dua, bilgiyi yeterli bulmamanın duasıdır."
        ),
        Zikir(
            id: "vird-entes-selam",
            arapca: "اَللّٰهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ",
            okunus: "Allâhümme ente's-selâmü ve minke's-selâm, tebârekte yâ ze'l-celâli ve'l-ikrâm",
            anlam: "Allah'ım! Selâm sensin, selâmet sendendir. Ey celâl ve ikram sahibi, sen yücesin.",
            hedef: 1,
            kategori: .temel,
            kaynak: "Müslim, Mesâcid 135",
            etiket: "Namaz tesbihatı",
            icsellestirme: "Namazdan çıkarken söyle — Selâm'dan geldin, Selâm'a dönüyorsun; namaz içindeki huzuru dışarı taşı."
        ),
        Zikir(
            id: "vird-mukallibe-kulub",
            arapca: "يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلٰى دِينِكَ",
            okunus: "Yâ Mukallibe'l-kulûb, sebbit kalbî alâ dînik",
            anlam: "Ey kalpleri çeviren! Kalbimi dinin üzere sabit kıl.",
            hedef: 1,
            kategori: .temel,
            kaynak: "Tirmizî, Kader 7",
            etiket: "Kapanış duası",
            icsellestirme: "Kararsız kaldığın, kalbinin değiştiğini hissettiğin bir konuyu düşünerek söyle — kalbin kimin elinde olduğunu hatırla."
        ),
        Zikir(
            id: "vird-kaviyy-aziz",
            arapca: "يَا قَوِيُّ يَا عَزِيزُ",
            okunus: "Yâ Kaviyyu yâ Azîz",
            anlam: "Ey kuvveti sonsuz, ey yenilmez olan!",
            hedef: 33,
            kategori: .temel,
            kaynak: "Şûrâ 42/19",
            etiket: "Kibirsiz özgüven",
            icsellestirme: "Başardığın bir şeyle övündüğün an çek — gücün gerçek kaynağını hatırla, kibir değil dayanak olsun."
        ),
        Zikir(
            id: "vird-gafur-vedud",
            arapca: "يَا غَفُورُ يَا وَدُودُ",
            okunus: "Yâ Gafûru yâ Vedûd",
            anlam: "Ey çok bağışlayan, ey çok seven ve sevilen!",
            hedef: 33,
            kategori: .temel,
            kaynak: "Bürûc 85/14",
            etiket: "Bağışlama ve sevgi",
            icsellestirme: "Sert davrandığın birini düşünerek çek — güç sevgiyle birleşmezse sertliğe döner, ikisini birlikte iste."
        ),
        Zikir(
            id: "vird-masaallah",
            arapca: "مَا شَاءَ اللّٰهُ لَا قُوَّةَ إِلَّا بِاللّٰهِ",
            okunus: "Mâşâallâh, lâ kuvvete illâ billâh",
            anlam: "Allah dilemiştir, güç ancak Allah'tandır.",
            hedef: 3,
            kategori: .temel,
            kaynak: "Kehf 18/39",
            etiket: "Kibirden koruma",
            icsellestirme: "Bir başarını paylaşmadan önce içinden söyle — övünme dürtüsünü, bunu kime borçlu olduğunu hatırlayarak kes."
        ),
        Zikir(
            id: "vird-rabbishrah",
            arapca: "رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي يَفْقَهُوا قَوْلِي",
            okunus: "Rabbişrah lî sadrî, ve yessir lî emrî, vahlul ukdeten min lisânî, yefkahû kavlî",
            anlam: "Rabbim! Göğsümü genişlet, işimi kolaylaştır, dilimden düğümü çöz ki sözümü anlasınlar.",
            hedef: 3,
            kategori: .temel,
            kaynak: "Tâhâ 20/25-28",
            etiket: "Ferahlık duası",
            icsellestirme: "Kalabalık, dağınık hissettiğin an oku — Mûsâ'nın (a.s.) bu duası, konuşamayacak kadar tıkandığı anda geldi."
        )
    ]

    /// **Üç Kapı virdi** — kıyâm (erteleme), fetih (kavrayış), sekîne (huzur).
    ///
    /// Merkezinde "Yâ Hayyu yâ Kayyûm" durur: Kayyûm kıyâm kökünden gelir, ayakta
    /// duran ve ayakta tutan demektir. Gelenekte ism-i a'zamın bu ikilide olduğu
    /// görüşü güçlüdür.
    static let ucKapi = Vird(
        id: "vird-uc-kapi",
        baslik: "Üç Kapı Virdi",
        ozet: "Kıyâm · Fetih · Sekîne",
        bolumler: [
        VirdBolumu(
            id: "acilis",
            baslik: "Açılış",
            altBaslik: "İstiğfar ve salavât",
            aciklama: "İstiğfar önce gelir.",
            simge: "sunrise",
            adimlar: [
            VirdAdimi(
                id: "acilis-istigfar",
                arapca: "أَسْتَغْفِرُ اللّٰهَ",
                okunus: "Estağfirullâh",
                anlam: "Allah'tan bağışlanma dilerim.",
                adet: 25,
                kaynak: "Müslim, Zikir 41",
                not: "İstiğfar önce gelir.",
                zikirID: "temel-istigfar"
            ),
            VirdAdimi(
                id: "acilis-salavat",
                arapca: "اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ",
                okunus: "Allâhümme salli alâ seyyidinâ Muhammed",
                anlam: "Allah'ım! Efendimiz Muhammed'e salât eyle.",
                adet: 11,
                kaynak: "Ahzâb 33/56",
                not: "",
                zikirID: "temel-salavat"
            )
            ]
        ),
        VirdBolumu(
            id: "kiyam",
            baslik: "Kıyâm Kapısı",
            altBaslik: "Ertelemeyi kesen",
            aciklama: "Kıyâm: kalkmak, başlamak, ayakta durmak. Erteleme, gevşeklik ve “sonra”nın ilacı.",
            simge: "figure.stand",
            adimlar: [
            VirdAdimi(
                id: "kiyam-hayy-kayyum",
                arapca: "يَا حَيُّ يَا قَيُّومُ",
                okunus: "Yâ Hayyu yâ Kayyûm",
                anlam: "Ey ezelî diri, ey her şeyi ayakta tutan!",
                adet: 100,
                kaynak: "Tirmizî, Deavât 64",
                not: "Virdin omurgası. Kayyûm, kıyâm kökündendir: ayakta duran ve ayakta tutan — ertelemenin kelime olarak zıddı. Hayy ise dirilik; uyuşukluğun değil.",
                zikirID: "vird-hayy-kayyum"
            ),
            VirdAdimi(
                id: "kiyam-kaviyy-metin",
                arapca: "يَا قَوِيُّ يَا مَتِينُ",
                okunus: "Yâ Kaviyyu yâ Metîn",
                anlam: "Ey kuvveti sonsuz, ey sarsılmaz sağlam!",
                adet: 33,
                kaynak: "",
                not: "Kuvvet ve sebat. Metîn, gevşemeyen demektir.",
                zikirID: "vird-kaviyy-metin"
            ),
            VirdAdimi(
                id: "kiyam-bais",
                arapca: "يَا بَاعِثُ",
                okunus: "Yâ Bâis",
                anlam: "Ey ölüleri dirilten, ey harekete geçiren!",
                adet: 33,
                kaynak: "Tirmizî, Deavât 82",
                not: "Uyandıran, kaldıran isim.",
                zikirID: "esma-49"
            ),
            VirdAdimi(
                id: "kiyam-acz-kesel",
                arapca: "اَللّٰهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ",
                okunus: "Allâhümme innî eûzü bike mine'l-aczi ve'l-kesel",
                anlam: "Allah'ım! Acizlikten ve tembellikten sana sığınırım.",
                adet: 7,
                kaynak: "Buhârî, Deavât 38; Müslim, Zikir 50",
                not: "Tembellikten sığınmanın nebevî lafzı budur.",
                zikirID: "vird-acz-kesel"
            )
            ]
        ),
        VirdBolumu(
            id: "fetih",
            baslik: "Fetih Kapısı",
            altBaslik: "Kavrayış",
            aciklama: "Fetih: açılma, kavrama, nüfuz etme.",
            simge: "key",
            adimlar: [
            VirdAdimi(
                id: "fetih-fettah-alim",
                arapca: "يَا فَتَّاحُ يَا عَلِيمُ",
                okunus: "Yâ Fettâhu yâ Alîm",
                anlam: "Ey kapalı olanı açan, ey her şeyi bilen!",
                adet: 100,
                kaynak: "",
                not: "Fetih: açılma, kavrama, nüfuz etme.",
                zikirID: "vird-fettah-alim"
            ),
            VirdAdimi(
                id: "fetih-latif-habir",
                arapca: "يَا لَطِيفُ يَا خَبِيرُ",
                okunus: "Yâ Latîfu yâ Habîr",
                anlam: "Ey en ince işleri bilen, ey her şeyden haberdar olan!",
                adet: 33,
                kaynak: "",
                not: "İnceyi görmek, gözden kaçanı fark etmek.",
                zikirID: "vird-latif-habir"
            ),
            VirdAdimi(
                id: "fetih-hakim",
                arapca: "يَا حَكِيمُ",
                okunus: "Yâ Hakîm",
                anlam: "Ey her işi hikmetli, her hükmü yerinde olan!",
                adet: 33,
                kaynak: "Tirmizî, Deavât 82",
                not: "Bilgiyi yerli yerine koyma.",
                zikirID: "esma-46"
            ),
            VirdAdimi(
                id: "fetih-zidni-ilma",
                arapca: "رَبِّ زِدْنِي عِلْمًا",
                okunus: "Rabbi zidnî ilmâ",
                anlam: "Rabbim! İlmimi artır.",
                adet: 7,
                kaynak: "Tâhâ 20/114",
                not: "",
                zikirID: "vird-zidni-ilma"
            )
            ]
        ),
        VirdBolumu(
            id: "sekine",
            baslik: "Sekîne Kapısı",
            altBaslik: "Anksiyete ve vesvese",
            aciklama: "Sekîne: vesvesesiz sükûnet. İlk iki kapı sekîne olmadan verilirse ortaya keskin ama gergin bir zihin çıkar.",
            simge: "leaf",
            adimlar: [
            VirdAdimi(
                id: "sekine-mumin",
                arapca: "يَا مُؤْمِنُ",
                okunus: "Yâ Mü'min",
                anlam: "Ey güven veren, emin kılan!",
                adet: 33,
                kaynak: "Tirmizî, Deavât 82",
                not: "Emniyet veren isim; korkuyu kesen budur.",
                zikirID: "esma-06"
            ),
            VirdAdimi(
                id: "sekine-selam",
                arapca: "يَا سَلَامُ",
                okunus: "Yâ Selâm",
                anlam: "Ey esenlik veren!",
                adet: 33,
                kaynak: "Tirmizî, Deavât 82",
                not: "",
                zikirID: "esma-05"
            ),
            VirdAdimi(
                id: "sekine-hasbunallah",
                arapca: "حَسْبُنَا اللّٰهُ وَنِعْمَ الْوَكِيلُ",
                okunus: "Hasbünallâhu ve ni'me'l-vekîl",
                anlam: "Allah bize yeter, O ne güzel vekildir.",
                adet: 33,
                kaynak: "Âl-i İmrân 3/173",
                not: "Endişe ve “ya olmazsa” hâli için.",
                zikirID: "temel-hasbunallah"
            ),
            VirdAdimi(
                id: "sekine-felak",
                arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ مِن شَرِّ مَا خَلَقَ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ وَمِن شَرِّ ٱلنَّفَّـٰثَٰتِ فِي ٱلۡعُقَدِ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ",
                okunus: "Felak sûresi",
                anlam: "Kul eûzü bi-rabbi'l-felak…",
                adet: 3,
                kaynak: "Ebû Dâvûd, Edeb 101",
                not: "",
                zikirID: "vakit-felak"
            ),
            VirdAdimi(
                id: "sekine-nas",
                arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ مَلِكِ ٱلنَّاسِ إِلَٰهِ ٱلنَّاسِ مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ ٱلَّذِي يُوَسۡوِسُ فِي صُدُورِ ٱلنَّاسِ مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ",
                okunus: "Nâs sûresi",
                anlam: "Kul eûzü bi-rabbi'n-nâs…",
                adet: 3,
                kaynak: "Ebû Dâvûd, Edeb 101",
                not: "Nâs sûresi vesveseyi adıyla anar: el-vesvâsi'l-hannâs.",
                zikirID: "vakit-nas"
            ),
            VirdAdimi(
                id: "sekine-nur",
                arapca: "يَا نُورُ",
                okunus: "Yâ Nûr",
                anlam: "Ey nurlandıran, kalpleri ve âlemleri aydınlatan!",
                adet: 33,
                kaynak: "Tirmizî, Deavât 82",
                not: "",
                zikirID: "esma-93"
            )
            ]
        ),
        VirdBolumu(
            id: "kapanis",
            baslik: "Kapanış",
            altBaslik: "Salavât ve sebat",
            aciklama: "Kalpleri çeviren O'dur; sebat da O'ndan istenir.",
            simge: "sunset",
            adimlar: [
            VirdAdimi(
                id: "kapanis-salavat",
                arapca: "اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ",
                okunus: "Allâhümme salli alâ seyyidinâ Muhammed",
                anlam: "Allah'ım! Efendimiz Muhammed'e salât eyle.",
                adet: 11,
                kaynak: "Ahzâb 33/56",
                not: "",
                zikirID: "temel-salavat"
            ),
            VirdAdimi(
                id: "kapanis-mukallibe",
                arapca: "يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلٰى دِينِكَ",
                okunus: "Yâ Mukallibe'l-kulûb, sebbit kalbî alâ dînik",
                anlam: "Ey kalpleri çeviren! Kalbimi dinin üzere sabit kıl.",
                adet: 1,
                kaynak: "Tirmizî, Kader 7",
                not: "Kalpleri çeviren O'dur; sebat da O'ndan istenir.",
                zikirID: "vird-mukallibe-kulub"
            )
            ]
        )
        ],
        olcuNotu: "Bu düzen bilerek cemâlî ağırlıklıdır. Celâlî isimleri (Kahhâr, Cebbâr, Müntakim gibi) yüksek adetlerle ve rehbersiz çekmek gelenekte kabz verir: zihin keskinleşir ama göğüs daralır. Burada Hayy, Latîf, Mü'min, Selâm ve Nûr ağırlıklı gidilmesi bir tercih değil, ölçüdür — ferah bir keskinlik içindir.",
        vakitNotu: "Seherde, farzdan önce. Olmuyorsa sabah namazından sonra — ama her gün aynı vakitte.",
        devamNotu: "Virdin semeresi adette değil devamdadır. “Amellerin Allah'a en sevimlisi, az da olsa devamlı olanıdır.” (Buhârî, Îmân 32) Bir gün 1000 çekip on gün bırakmak, her gün 100 çekmenin yanında hiçbir şeydir.\n\nVird, doğru işi doğru zamanda yapmanın ilacı olmadan önce antrenmanıdır: canın istemese de her sabah aynı saatte oturmak, günün ilk doğru işidir. Adetleri kaldıramayacağın kadar yüksek tutma — tutamadığın vird seni ertelemeye alıştırır, yani tam tersini yapar."
    )

    /// **Sade vird** — istiğfara ek, tek kapılık kısa ilave.
    ///
    /// Üç Kapı'nın küçültülmüşü değil; ayrı bir tercihtir: mevcut istiğfar
    /// pratiğine dokunmadan üstüne sadece iki kalem koymak isteyenler için.
    static let sadeIkili = Vird(
        id: "vird-sade-ikili",
        baslik: "Salavât · Yâ Hayyu Yâ Kayyûm",
        ozet: "İstiğfara ek, sade iki kalem",
        bolumler: [
            VirdBolumu(
                id: "sade-tek",
                baslik: "Ek Vird",
                altBaslik: "Salavât ve Yâ Hayyu yâ Kayyûm",
                aciklama: "İstiğfarın olduğu gibi kalır; bunun üstüne sadece bu ikisi eklenir, adet artırılmaz.",
                simge: "circle.grid.2x1",
                adimlar: [
                    VirdAdimi(
                        id: "sade-salavat",
                        arapca: "اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ",
                        okunus: "Allâhümme salli alâ seyyidinâ Muhammed",
                        anlam: "Allah'ım! Efendimiz Muhammed'e salât eyle.",
                        adet: 100,
                        kaynak: "Ahzâb 33/56",
                        not: "",
                        zikirID: "temel-salavat"
                    ),
                    VirdAdimi(
                        id: "sade-hayy-kayyum",
                        arapca: "يَا حَيُّ يَا قَيُّومُ",
                        okunus: "Yâ Hayyu yâ Kayyûm",
                        anlam: "Ey ezelî diri, ey her şeyi ayakta tutan!",
                        adet: 100,
                        kaynak: "Tirmizî, Deavât 64",
                        not: "",
                        zikirID: "vird-hayy-kayyum"
                    )
                ]
            )
        ],
        olcuNotu: "İki isim de cemâlî: Hayy dirilik, Kayyûm ayakta tutmak. İstiğfar ile çelişmez, üstüne biner; ayrıca celâlî bir isim eklemeye gerek yok.",
        vakitNotu: "İstiğfarına eklediğin yerde, aynı oturumda okunur.",
        devamNotu: "Ölçü aynı kalır: altı ay sabit tut, adet artırmaya kalkma. Semere adette değil devamdadır."
    )

    /// **Namaz tesbihatı** — her farz namazın ardından okunan sıralı zikir.
    ///
    /// Çekirdeği hadiste sabittir: 33 tesbih, 33 hamd, 33 tekbir ve yüzü
    /// tamamlayan tevhid (Müslim, Mesâcid 146). Selâm sonrası istiğfar ile
    /// "Allâhümme ente's-selâm" da rivayete dayanır (Müslim, Mesâcid 135);
    /// salavâtın ve Âyetü'l-Kürsî'nin bu sıraya yerleşmesi Anadolu'da yerleşik
    /// uygulamadır — Âyetü'l-Kürsî'nin her farzın ardından okunması ayrıca
    /// rivayet edilmiştir (Nesâî, Amelü'l-yevm 100).
    static let tesbihat = Vird(
        id: "vird-tesbihat",
        baslik: "Namaz Tesbihatı",
        ozet: "Her farzın ardından · 33 · 33 · 33",
        bolumler: [
            VirdBolumu(
                id: "tesbihat-selam",
                baslik: "Selâm Sonrası",
                altBaslik: "İstiğfar, selâm ve salavât",
                aciklama: "Namazdan çıkar çıkmaz okunan kısım. Kişi namazını eksiksiz saymaz; önce istiğfar eder.",
                simge: "hands.and.sparkles",
                adimlar: [
                    VirdAdimi(
                        id: "tesbihat-istigfar",
                        arapca: "أَسْتَغْفِرُ اللّٰهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ",
                        okunus: "Estağfirullâhe'l-azîme ve etûbü ileyh",
                        anlam: "Yüce Allah'tan bağışlanma diler, O'na tövbe ederim.",
                        adet: 3,
                        kaynak: "Müslim, Mesâcid 135",
                        not: "Resûlullah (s.a.v.) namazdan selâm verince üç kere istiğfar ederdi.",
                        zikirID: "temel-istigfar-uzun"
                    ),
                    VirdAdimi(
                        id: "tesbihat-entes-selam",
                        arapca: "اَللّٰهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ",
                        okunus: "Allâhümme ente's-selâmü ve minke's-selâm, tebârekte yâ ze'l-celâli ve'l-ikrâm",
                        anlam: "Allah'ım! Selâm sensin, selâmet sendendir. Ey celâl ve ikram sahibi, sen yücesin.",
                        adet: 1,
                        kaynak: "Müslim, Mesâcid 135",
                        not: "Selâm veren, Selâm olandan selâmet diler.",
                        zikirID: "vird-entes-selam"
                    ),
                    VirdAdimi(
                        id: "tesbihat-salavat",
                        arapca: "اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ وَعَلٰى اٰلِ سَيِّدِنَا مُحَمَّدٍ",
                        okunus: "Allâhümme salli alâ seyyidinâ Muhammedin ve alâ âli seyyidinâ Muhammed",
                        anlam: "Allah'ım! Efendimiz Muhammed'e ve âline salât eyle.",
                        adet: 1,
                        kaynak: "Ahzâb 33/56",
                        not: "",
                        zikirID: "temel-salavat"
                    )
                ]
            ),
            VirdBolumu(
                id: "tesbihat-kursi",
                baslik: "Âyetü'l-Kürsî",
                altBaslik: "Bakara 2/255",
                aciklama: "Her farz namazın ardından okunması rivayet edilmiştir.",
                simge: "book.closed",
                adimlar: [
                    VirdAdimi(
                        id: "tesbihat-ayetelkursi",
                        arapca: "ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُۚ لَا تَأۡخُذُهُۥ سِنَةٞ وَلَا نَوۡمٞۚ لَّهُۥ مَا فِي ٱلسَّمَٰوَٰتِ وَمَا فِي ٱلۡأَرۡضِۗ مَن ذَا ٱلَّذِي يَشۡفَعُ عِندَهُۥٓ إِلَّا بِإِذۡنِهِۦۚ يَعۡلَمُ مَا بَيۡنَ أَيۡدِيهِمۡ وَمَا خَلۡفَهُمۡۖ وَلَا يُحِيطُونَ بِشَيۡءٖ مِّنۡ عِلۡمِهِۦٓ إِلَّا بِمَا شَآءَۚ وَسِعَ كُرۡسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلۡأَرۡضَۖ وَلَا يَـُٔودُهُۥ حِفۡظُهُمَاۚ وَهُوَ ٱلۡعَلِيُّ ٱلۡعَظِيمُ",
                        okunus: "Âyetü'l-Kürsî",
                        anlam: "Allah… O'ndan başka ilah yoktur; diridir, her şeyi ayakta tutandır…",
                        adet: 1,
                        kaynak: "Bakara 2/255; Nesâî, Amelü'l-yevm 100",
                        not: "Sayaç bir kere içindir: âyet bitince ilerlet.",
                        zikirID: "vakit-ayetelkursi"
                    )
                ]
            ),
            VirdBolumu(
                id: "tesbihat-otuzuc",
                baslik: "Tesbih · Hamd · Tekbir",
                altBaslik: "33 · 33 · 33",
                aciklama: "Tesbihatın çekirdeği. Adetler hadiste sabittir; artırmaya gerek yoktur.",
                simge: "circle.hexagongrid",
                adimlar: [
                    VirdAdimi(
                        id: "tesbihat-subhanallah",
                        arapca: "سُبْحَانَ اللّٰهِ",
                        okunus: "Sübhânallâh",
                        anlam: "Allah'ı bütün eksikliklerden tenzih ederim.",
                        adet: 33,
                        kaynak: "Müslim, Mesâcid 146",
                        not: "Önce tenzih: O'nun noksandan uzak oluşu.",
                        zikirID: "temel-subhanallah"
                    ),
                    VirdAdimi(
                        id: "tesbihat-elhamdulillah",
                        arapca: "اَلْحَمْدُ لِلّٰهِ",
                        okunus: "Elhamdülillâh",
                        anlam: "Hamd, âlemlerin Rabbi Allah'a mahsustur.",
                        adet: 33,
                        kaynak: "Müslim, Mesâcid 146",
                        not: "Sonra hamd: verilenin O'ndan bilinmesi.",
                        zikirID: "temel-elhamdulillah"
                    ),
                    VirdAdimi(
                        id: "tesbihat-allahuekber",
                        arapca: "اَللّٰهُ أَكْبَرُ",
                        okunus: "Allâhu ekber",
                        anlam: "Allah her şeyden büyüktür.",
                        adet: 33,
                        kaynak: "Müslim, Mesâcid 146",
                        not: "Sonra tekbir: kalan her şeyin küçülmesi.",
                        zikirID: "temel-allahuekber"
                    )
                ]
            ),
            VirdBolumu(
                id: "tesbihat-yuz",
                baslik: "Yüzü Tamamlayan",
                altBaslik: "Tevhid",
                aciklama: "Doksan dokuzu yüze tamamlayan cümle.",
                simge: "checkmark.seal",
                adimlar: [
                    VirdAdimi(
                        id: "tesbihat-tevhid",
                        arapca: "لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيرٌ",
                        okunus: "Lâ ilâhe illallâhu vahdehû lâ şerîke leh, lehü'l-mülkü ve lehü'l-hamdü ve hüve alâ külli şey'in kadîr",
                        anlam: "Allah birdir, ortağı yoktur. Mülk O'nun, hamd O'nadır; O her şeye kadirdir.",
                        adet: 1,
                        kaynak: "Müslim, Mesâcid 146",
                        not: "“Kim her namazın ardından otuz üç tesbih, otuz üç hamd, otuz üç tekbir çeker, yüzü de bu cümleyle tamamlarsa, günahları deniz köpüğü kadar da olsa bağışlanır.”",
                        zikirID: "temel-tevhid-tam"
                    )
                ]
            )
        ],
        olcuNotu: "Adetler burada tercih değil, rivayetin kendisidir: 33 · 33 · 33 ve yüzü tamamlayan tevhid. Artırmak fazilet getirmez, düzeni bozar. Selâm sonrası istiğfar ile “Allâhümme ente's-selâm” da rivayete dayanır; salavâtın ve Âyetü'l-Kürsî'nin buradaki yeri ise Anadolu'da yerleşik uygulamadır. Sen kendi öğrendiğin tertibi sürdürüyorsan onu bırakma — bu ekran onun yerine geçmek için değil, sayıyı takip etmek içindir.",
        vakitNotu: "Her farz namazın ardından, selâmın hemen arkasından. Sünnet kılınacaksa yaygın uygulama tesbihatı sünnetten sonraya bırakmaktır; sabah ve akşamda ayrıca sabah–akşam ezkârı gelir.",
        devamNotu: "Günde beş vakit, her vakit yüz altı zikir. Bu, uygulamadaki en çok tekrarlanan virddir; tam da bu yüzden en kolay savsaklanandır. Bir vakti kaçırınca telafi etmeye çalışma, bir sonraki vakitte yerinden devam et — vird, borç değil alışkanlıktır."
    )

    /// **Sabah ezkârı** — me'sûr sabah zikirlerinin sıralı hâli.
    static let sabahEzkari = Vird(
        id: "vird-sabah-ezkari",
        baslik: "Sabah Ezkârı",
        ozet: "Me'sûr sabah zikirleri",
        bolumler: [
            VirdBolumu(
                id: "sabah-kuran",
                baslik: "Kur'ân",
                altBaslik: "Âyetü'l-Kürsî ve üç kul",
                aciklama: "Ezkârın başı: âyetle korunmak.",
                simge: "book.closed",
                adimlar: [
                    VirdAdimi(
                        id: "sabah-ayetelkursi",
                        arapca: "ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُۚ لَا تَأۡخُذُهُۥ سِنَةٞ وَلَا نَوۡمٞۚ لَّهُۥ مَا فِي ٱلسَّمَٰوَٰتِ وَمَا فِي ٱلۡأَرۡضِۗ مَن ذَا ٱلَّذِي يَشۡفَعُ عِندَهُۥٓ إِلَّا بِإِذۡنِهِۦۚ يَعۡلَمُ مَا بَيۡنَ أَيۡدِيهِمۡ وَمَا خَلۡفَهُمۡۖ وَلَا يُحِيطُونَ بِشَيۡءٖ مِّنۡ عِلۡمِهِۦٓ إِلَّا بِمَا شَآءَۚ وَسِعَ كُرۡسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلۡأَرۡضَۖ وَلَا يَـُٔودُهُۥ حِفۡظُهُمَاۚ وَهُوَ ٱلۡعَلِيُّ ٱلۡعَظِيمُ",
                        okunus: "Âyetü'l-Kürsî",
                        anlam: "Kim sabah akşam okursa Allah'ın korumasındadır",
                        adet: 1,
                        kaynak: "Bakara 2/255; Nesâî, Amelü'l-yevm 100",
                        not: "Sabah ve akşam okuyanın Allah'ın korumasında olduğu rivayet edilir.",
                        zikirID: "vakit-ayetelkursi"
                    ),
                    VirdAdimi(
                        id: "sabah-ihlas",
                        arapca: "قُلۡ هُوَ ٱللَّهُ أَحَدٌ ٱللَّهُ ٱلصَّمَدُ لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ وَلَمۡ يَكُن لَّهُۥ كُفُوًا أَحَدُۢ",
                        okunus: "İhlâs sûresi",
                        anlam: "Kul hüvellâhü ehad…",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
                        not: "",
                        zikirID: "vakit-ihlas"
                    ),
                    VirdAdimi(
                        id: "sabah-felak",
                        arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ مِن شَرِّ مَا خَلَقَ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ وَمِن شَرِّ ٱلنَّفَّـٰثَٰتِ فِي ٱلۡعُقَدِ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ",
                        okunus: "Felak sûresi",
                        anlam: "Kul eûzü bi-rabbi'l-felak…",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
                        not: "",
                        zikirID: "vakit-felak"
                    ),
                    VirdAdimi(
                        id: "sabah-nas",
                        arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ مَلِكِ ٱلنَّاسِ إِلَٰهِ ٱلنَّاسِ مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ ٱلَّذِي يُوَسۡوِسُ فِي صُدُورِ ٱلنَّاسِ مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ",
                        okunus: "Nâs sûresi",
                        anlam: "Kul eûzü bi-rabbi'n-nâs…",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
                        not: "Üçü de üçer kere: “her şeye karşı sana yeter” denilen okuma budur.",
                        zikirID: "vakit-nas"
                    )
                ]
            ),
            VirdBolumu(
                id: "sabah-giris",
                baslik: "Güne Girerken",
                altBaslik: "Asbahnâ ve seyyidü'l-istiğfâr",
                aciklama: "Sabaha çıkmanın kendisi bir nimettir; önce onun ikrarı, sonra istiğfar.",
                simge: "sunrise",
                adimlar: [
                    VirdAdimi(
                        id: "sabah-asbahna",
                        arapca: "أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلّٰهِ وَالْحَمْدُ لِلّٰهِ، لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ",
                        okunus: "Asbahnâ ve asbaha'l-mülkü lillâhi ve'l-hamdü lillâh, lâ ilâhe illallâhu vahdehû lâ şerîke leh",
                        anlam: "Sabaha erdik, mülk de Allah'ın oldu; hamd Allah'a mahsustur",
                        adet: 1,
                        kaynak: "Müslim, Zikir 75",
                        not: "",
                        zikirID: "vakit-asbahna"
                    ),
                    VirdAdimi(
                        id: "sabah-seyyidul-istigfar",
                        arapca: "اَللّٰهُمَّ أَنْتَ رَبِّي لَا إِلٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلٰى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي، فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
                        okunus: "Seyyidü'l-istiğfâr",
                        anlam: "İstiğfarların efendisi — Allah'ım, sen benim Rabbimsin…",
                        adet: 1,
                        kaynak: "Buhârî, Deavât 2",
                        not: "İstiğfarların efendisi. Sabah okuyup o gün vefat edenin cennetlik olacağı rivayet edilir.",
                        zikirID: "vakit-seyyidul-istigfar"
                    )
                ]
            ),
            VirdBolumu(
                id: "sabah-siginma",
                baslik: "Sığınma",
                altBaslik: "Üç kalem koruma",
                aciklama: "Zarardan, mahlûkatın şerrinden ve yetersizlik korkusundan sığınma.",
                simge: "shield",
                adimlar: [
                    VirdAdimi(
                        id: "sabah-bismillahillezi",
                        arapca: "بِسْمِ اللّٰهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ",
                        okunus: "Bismillâhillezî lâ yedurru mea'smihî şey'ün fi'l-ardı velâ fi's-semâi ve hüve's-semîu'l-alîm",
                        anlam: "O Allah'ın adıyla ki, O'nun adı anıldığında yerde ve gökte hiçbir şey zarar veremez",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13",
                        not: "Üç kere okuyana ansızın gelen belanın dokunmayacağı rivayet edilir.",
                        zikirID: "vakit-bismillahillezi"
                    ),
                    VirdAdimi(
                        id: "sabah-euzu-kelimat",
                        arapca: "أَعُوذُ بِكَلِمَاتِ اللّٰهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ",
                        okunus: "Eûzü bi-kelimâtillâhi't-tâmmâti min şerri mâ halak",
                        anlam: "Yarattıklarının şerrinden Allah'ın eksiksiz kelimelerine sığınırım",
                        adet: 3,
                        kaynak: "Müslim, Zikir 54",
                        not: "Özellikle akşam için rivayet edilmiştir; sabah da okunagelmiştir.",
                        zikirID: "vakit-euzu-kelimat"
                    ),
                    VirdAdimi(
                        id: "sabah-hasbiyallah",
                        arapca: "حَسْبِيَ اللّٰهُ لَا إِلٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ",
                        okunus: "Hasbiyallâhu lâ ilâhe illâ hû, aleyhi tevekkeltü ve hüve rabbü'l-arşi'l-azîm",
                        anlam: "Allah bana yeter, O'ndan başka ilah yoktur; O'na tevekkül ettim",
                        adet: 7,
                        kaynak: "Tevbe 9/129; Ebû Dâvûd, Edeb 101",
                        not: "Yedi kere: “Allah bana yeter” — kifayet, kişinin kendi gücünden değil O'ndan beklenir.",
                        zikirID: "vakit-hasbiyallah"
                    )
                ]
            ),
            VirdBolumu(
                id: "sabah-riza",
                baslik: "Rızâ ve Âfiyet",
                altBaslik: "Râzı olmak, esenlik istemek",
                aciklama: "Sığınmanın ardından istemek: önce rızâ ikrarı, sonra âfiyet duası.",
                simge: "heart",
                adimlar: [
                    VirdAdimi(
                        id: "sabah-raditu",
                        arapca: "رَضِيتُ بِاللّٰهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا",
                        okunus: "Radîtü billâhi rabben ve bi'l-islâmi dînen ve bi-Muhammedin (sav) nebiyyâ",
                        anlam: "Rab olarak Allah'tan, din olarak İslâm'dan, peygamber olarak Muhammed'den razı oldum",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13",
                        not: "Rab olarak Allah'a, din olarak İslâm'a, peygamber olarak Hz. Muhammed'e râzı olmanın ikrarı.",
                        zikirID: "vakit-raditu"
                    ),
                    VirdAdimi(
                        id: "sabah-afiyet",
                        arapca: "اَللّٰهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْاٰخِرَةِ",
                        okunus: "Allâhümme innî es'elüke'l-afve ve'l-âfiyete fi'd-dünyâ ve'l-âhirah",
                        anlam: "Allah'ım! Dünyada ve âhirette senden af ve âfiyet dilerim",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; İbn Mâce, Duâ 5",
                        not: "Peygamberimizin en çok istediği şeylerden: dünyada ve âhirette âfiyet.",
                        zikirID: "vakit-afiyet"
                    )
                ]
            ),
            VirdBolumu(
                id: "sabah-tesbih",
                baslik: "Tesbih ve Tevhid",
                altBaslik: "Yüz ve on",
                aciklama: "Ezkârın kapanışı: tesbih ve tevhid.",
                simge: "circle.hexagongrid",
                adimlar: [
                    VirdAdimi(
                        id: "sabah-tesbih-100",
                        arapca: "سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ",
                        okunus: "Sübhânallâhi ve bi-hamdih",
                        anlam: "Kim sabah akşam yüz defa derse, kimse onunkinden üstün bir amelle gelemez",
                        adet: 100,
                        kaynak: "Müslim, Zikir 28",
                        not: "Sabah ve akşam yüzer kere okuyanın günahlarının deniz köpüğü kadar da olsa bağışlandığı rivayet edilir.",
                        zikirID: "vakit-tesbih-100"
                    ),
                    VirdAdimi(
                        id: "sabah-tevhid-100",
                        arapca: "لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيرٌ",
                        okunus: "Lâ ilâhe illallâhu vahdehû…",
                        anlam: "Yüz defa okuyana on köle azadı sevabı yazılır",
                        adet: 10,
                        kaynak: "Buhârî, Deavât 65",
                        not: "Günde yüz kere okunanın sabah–akşam tertibindeki payı; kalanını gün içinde tamamlayabilirsin.",
                        zikirID: "vakit-tevhid-100"
                    )
                ]
            )
        ],
        olcuNotu: "Bütün adımlar me'sûrdur: metinler ve adetler rivayetten gelir, uydurulmuş bir tertip değildir. Sıralama ise gelenekte yaygın olanıdır; başka derlemelerde sıra değişebilir, mesele sıra değil metnin kendisidir. Kaynağı olmayan hiçbir şey eklenmemiştir.",
        vakitNotu: "Sabah namazından sonra, güneş doğana kadar. Kaçırırsan öğleye kadar okunabilir — vakti geçti diye büsbütün bırakma.",
        devamNotu: "Yüz kırk bir zikir kulağa çok gelir ama çoğu birer üçer; asıl yükü sondaki yüz taşır. Sabah acelen varsa ilk üç bölümü oku, tesbihi gün içine yay. Her gün eksik okumak, haftada bir tam okumaktan iyidir."
    )

    /// **Akşam ezkârı** — sabahın akşam karşılığı; metinler aynı, girişte
    /// "emseynâ" ve sonda Bakara'nın son iki âyeti farklıdır.
    static let aksamEzkari = Vird(
        id: "vird-aksam-ezkari",
        baslik: "Akşam Ezkârı",
        ozet: "Me'sûr akşam zikirleri",
        bolumler: [
            VirdBolumu(
                id: "aksam-kuran",
                baslik: "Kur'ân",
                altBaslik: "Âyetü'l-Kürsî ve üç kul",
                aciklama: "Ezkârın başı: âyetle korunmak.",
                simge: "book.closed",
                adimlar: [
                    VirdAdimi(
                        id: "aksam-ayetelkursi",
                        arapca: "ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُۚ لَا تَأۡخُذُهُۥ سِنَةٞ وَلَا نَوۡمٞۚ لَّهُۥ مَا فِي ٱلسَّمَٰوَٰتِ وَمَا فِي ٱلۡأَرۡضِۗ مَن ذَا ٱلَّذِي يَشۡفَعُ عِندَهُۥٓ إِلَّا بِإِذۡنِهِۦۚ يَعۡلَمُ مَا بَيۡنَ أَيۡدِيهِمۡ وَمَا خَلۡفَهُمۡۖ وَلَا يُحِيطُونَ بِشَيۡءٖ مِّنۡ عِلۡمِهِۦٓ إِلَّا بِمَا شَآءَۚ وَسِعَ كُرۡسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلۡأَرۡضَۖ وَلَا يَـُٔودُهُۥ حِفۡظُهُمَاۚ وَهُوَ ٱلۡعَلِيُّ ٱلۡعَظِيمُ",
                        okunus: "Âyetü'l-Kürsî",
                        anlam: "Kim sabah akşam okursa Allah'ın korumasındadır",
                        adet: 1,
                        kaynak: "Bakara 2/255; Nesâî, Amelü'l-yevm 100",
                        not: "Sabah ve akşam okuyanın Allah'ın korumasında olduğu rivayet edilir.",
                        zikirID: "vakit-ayetelkursi"
                    ),
                    VirdAdimi(
                        id: "aksam-ihlas",
                        arapca: "قُلۡ هُوَ ٱللَّهُ أَحَدٌ ٱللَّهُ ٱلصَّمَدُ لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ وَلَمۡ يَكُن لَّهُۥ كُفُوًا أَحَدُۢ",
                        okunus: "İhlâs sûresi",
                        anlam: "Kul hüvellâhü ehad…",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
                        not: "",
                        zikirID: "vakit-ihlas"
                    ),
                    VirdAdimi(
                        id: "aksam-felak",
                        arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ مِن شَرِّ مَا خَلَقَ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ وَمِن شَرِّ ٱلنَّفَّـٰثَٰتِ فِي ٱلۡعُقَدِ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ",
                        okunus: "Felak sûresi",
                        anlam: "Kul eûzü bi-rabbi'l-felak…",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
                        not: "",
                        zikirID: "vakit-felak"
                    ),
                    VirdAdimi(
                        id: "aksam-nas",
                        arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ مَلِكِ ٱلنَّاسِ إِلَٰهِ ٱلنَّاسِ مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ ٱلَّذِي يُوَسۡوِسُ فِي صُدُورِ ٱلنَّاسِ مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ",
                        okunus: "Nâs sûresi",
                        anlam: "Kul eûzü bi-rabbi'n-nâs…",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
                        not: "Üçü de üçer kere: “her şeye karşı sana yeter” denilen okuma budur.",
                        zikirID: "vakit-nas"
                    )
                ]
            ),
            VirdBolumu(
                id: "aksam-giris",
                baslik: "Akşama Girerken",
                altBaslik: "Emseynâ ve seyyidü'l-istiğfâr",
                aciklama: "Günü teslim etmek: mülk O'nun, hamd O'na.",
                simge: "sunset",
                adimlar: [
                    VirdAdimi(
                        id: "aksam-emseyna",
                        arapca: "أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلّٰهِ وَالْحَمْدُ لِلّٰهِ، لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ",
                        okunus: "Emseynâ ve emse'l-mülkü lillâhi ve'l-hamdü lillâh, lâ ilâhe illallâhu vahdehû lâ şerîke leh",
                        anlam: "Akşama erdik, mülk de Allah'ın oldu; hamd Allah'a mahsustur",
                        adet: 1,
                        kaynak: "Müslim, Zikir 75",
                        not: "",
                        zikirID: "vakit-emseyna"
                    ),
                    VirdAdimi(
                        id: "aksam-seyyidul-istigfar",
                        arapca: "اَللّٰهُمَّ أَنْتَ رَبِّي لَا إِلٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلٰى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي، فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
                        okunus: "Seyyidü'l-istiğfâr",
                        anlam: "İstiğfarların efendisi — Allah'ım, sen benim Rabbimsin…",
                        adet: 1,
                        kaynak: "Buhârî, Deavât 2",
                        not: "İstiğfarların efendisi. Akşam okuyup o gece vefat edenin cennetlik olacağı rivayet edilir.",
                        zikirID: "vakit-seyyidul-istigfar"
                    )
                ]
            ),
            VirdBolumu(
                id: "aksam-siginma",
                baslik: "Sığınma",
                altBaslik: "Üç kalem koruma",
                aciklama: "Zarardan, mahlûkatın şerrinden ve yetersizlik korkusundan sığınma.",
                simge: "shield",
                adimlar: [
                    VirdAdimi(
                        id: "aksam-bismillahillezi",
                        arapca: "بِسْمِ اللّٰهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ",
                        okunus: "Bismillâhillezî lâ yedurru mea'smihî şey'ün fi'l-ardı velâ fi's-semâi ve hüve's-semîu'l-alîm",
                        anlam: "O Allah'ın adıyla ki, O'nun adı anıldığında yerde ve gökte hiçbir şey zarar veremez",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13",
                        not: "Üç kere okuyana ansızın gelen belanın dokunmayacağı rivayet edilir.",
                        zikirID: "vakit-bismillahillezi"
                    ),
                    VirdAdimi(
                        id: "aksam-euzu-kelimat",
                        arapca: "أَعُوذُ بِكَلِمَاتِ اللّٰهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ",
                        okunus: "Eûzü bi-kelimâtillâhi't-tâmmâti min şerri mâ halak",
                        anlam: "Yarattıklarının şerrinden Allah'ın eksiksiz kelimelerine sığınırım",
                        adet: 3,
                        kaynak: "Müslim, Zikir 54",
                        not: "Özellikle akşam için rivayet edilmiştir; sabah da okunagelmiştir.",
                        zikirID: "vakit-euzu-kelimat"
                    ),
                    VirdAdimi(
                        id: "aksam-hasbiyallah",
                        arapca: "حَسْبِيَ اللّٰهُ لَا إِلٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ",
                        okunus: "Hasbiyallâhu lâ ilâhe illâ hû, aleyhi tevekkeltü ve hüve rabbü'l-arşi'l-azîm",
                        anlam: "Allah bana yeter, O'ndan başka ilah yoktur; O'na tevekkül ettim",
                        adet: 7,
                        kaynak: "Tevbe 9/129; Ebû Dâvûd, Edeb 101",
                        not: "Yedi kere: “Allah bana yeter” — kifayet, kişinin kendi gücünden değil O'ndan beklenir.",
                        zikirID: "vakit-hasbiyallah"
                    )
                ]
            ),
            VirdBolumu(
                id: "aksam-riza",
                baslik: "Rızâ ve Âfiyet",
                altBaslik: "Râzı olmak, esenlik istemek",
                aciklama: "Sığınmanın ardından istemek: önce rızâ ikrarı, sonra âfiyet duası.",
                simge: "heart",
                adimlar: [
                    VirdAdimi(
                        id: "aksam-raditu",
                        arapca: "رَضِيتُ بِاللّٰهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا",
                        okunus: "Radîtü billâhi rabben ve bi'l-islâmi dînen ve bi-Muhammedin (sav) nebiyyâ",
                        anlam: "Rab olarak Allah'tan, din olarak İslâm'dan, peygamber olarak Muhammed'den razı oldum",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13",
                        not: "Rab olarak Allah'a, din olarak İslâm'a, peygamber olarak Hz. Muhammed'e râzı olmanın ikrarı.",
                        zikirID: "vakit-raditu"
                    ),
                    VirdAdimi(
                        id: "aksam-afiyet",
                        arapca: "اَللّٰهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْاٰخِرَةِ",
                        okunus: "Allâhümme innî es'elüke'l-afve ve'l-âfiyete fi'd-dünyâ ve'l-âhirah",
                        anlam: "Allah'ım! Dünyada ve âhirette senden af ve âfiyet dilerim",
                        adet: 3,
                        kaynak: "Ebû Dâvûd, Edeb 101; İbn Mâce, Duâ 5",
                        not: "Peygamberimizin en çok istediği şeylerden: dünyada ve âhirette âfiyet.",
                        zikirID: "vakit-afiyet"
                    )
                ]
            ),
            VirdBolumu(
                id: "aksam-tesbih",
                baslik: "Tesbih ve Tevhid",
                altBaslik: "Yüz ve on",
                aciklama: "Ezkârın kapanışı: tesbih ve tevhid. Gece için son iki âyet.",
                simge: "circle.hexagongrid",
                adimlar: [
                    VirdAdimi(
                        id: "aksam-tesbih-100",
                        arapca: "سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ",
                        okunus: "Sübhânallâhi ve bi-hamdih",
                        anlam: "Kim sabah akşam yüz defa derse, kimse onunkinden üstün bir amelle gelemez",
                        adet: 100,
                        kaynak: "Müslim, Zikir 28",
                        not: "Sabah ve akşam yüzer kere okuyanın günahlarının deniz köpüğü kadar da olsa bağışlandığı rivayet edilir.",
                        zikirID: "vakit-tesbih-100"
                    ),
                    VirdAdimi(
                        id: "aksam-tevhid-100",
                        arapca: "لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيرٌ",
                        okunus: "Lâ ilâhe illallâhu vahdehû…",
                        anlam: "Yüz defa okuyana on köle azadı sevabı yazılır",
                        adet: 10,
                        kaynak: "Buhârî, Deavât 65",
                        not: "Günde yüz kere okunanın sabah–akşam tertibindeki payı; kalanını gün içinde tamamlayabilirsin.",
                        zikirID: "vakit-tevhid-100"
                    ),
                    VirdAdimi(
                        id: "aksam-amenerresulu",
                        arapca: "ءَامَنَ ٱلرَّسُولُ بِمَآ أُنزِلَ إِلَيۡهِ مِن رَّبِّهِۦ وَٱلۡمُؤۡمِنُونَۚ كُلٌّ ءَامَنَ بِٱللَّهِ وَمَلَـٰٓئِكَتِهِۦ وَكُتُبِهِۦ وَرُسُلِهِۦ لَا نُفَرِّقُ بَيۡنَ أَحَدٖ مِّن رُّسُلِهِۦۚ وَقَالُواْ سَمِعۡنَا وَأَطَعۡنَاۖ غُفۡرَانَكَ رَبَّنَا وَإِلَيۡكَ ٱلۡمَصِيرُ لَا يُكَلِّفُ ٱللَّهُ نَفۡسًا إِلَّا وُسۡعَهَاۚ لَهَا مَا كَسَبَتۡ وَعَلَيۡهَا مَا ٱكۡتَسَبَتۡۗ رَبَّنَا لَا تُؤَاخِذۡنَآ إِن نَّسِينَآ أَوۡ أَخۡطَأۡنَاۚ رَبَّنَا وَلَا تَحۡمِلۡ عَلَيۡنَآ إِصۡرٗا كَمَا حَمَلۡتَهُۥ عَلَى ٱلَّذِينَ مِن قَبۡلِنَاۚ رَبَّنَا وَلَا تُحَمِّلۡنَا مَا لَا طَاقَةَ لَنَا بِهِۦۖ وَٱعۡفُ عَنَّا وَٱغۡفِرۡ لَنَا وَٱرۡحَمۡنَآۚ أَنتَ مَوۡلَىٰنَا فَٱنصُرۡنَا عَلَى ٱلۡقَوۡمِ ٱلۡكَٰفِرِينَ",
                        okunus: "Âmene'r-Resûlü",
                        anlam: "Bakara sûresinin son iki âyeti — geceleyin okuyana yeter",
                        adet: 1,
                        kaynak: "Bakara 2/285-286; Buhârî, Fedâilü'l-Kur'ân 10",
                        not: "Bakara'nın son iki âyeti: “Geceleyin okuyana yeter.”",
                        zikirID: "vakit-amenerresulu"
                    )
                ]
            )
        ],
        olcuNotu: "Bütün adımlar me'sûrdur: metinler ve adetler rivayetten gelir. Sabah ezkârıyla aynı gövdeyi paylaşır; giriş cümlesi ile kapanıştaki iki âyet akşama özeldir. Sıralama gelenekte yaygın olanıdır.",
        vakitNotu: "İkindiden sonra, güneş batana kadar. Kaçırırsan yatsıya kadar okunabilir.",
        devamNotu: "Akşam ezkârı çoğu kişide sabahtan daha kolay tutar: gün biter, ev sakinleşir. Aynı saate bağla — vaktin kendisi hatırlatıcıdır."
    )

    /// **İzzet ve İnşirah virdi** — hocanın onayladığı, ADHD ve mod düzenlemesine
    /// yönelik iki kapılık ek program. Üç Kapı'dan bağımsız, ayrı bir virddir.
    static let izzetInsirah = Vird(
        id: "vird-izzet-insirah",
        baslik: "İzzet ve İnşirah Virdi",
        ozet: "Kibirsiz özgüven · Mod ve ferahlık",
        bolumler: [
            VirdBolumu(
                id: "izzet",
                baslik: "İzzet Kapısı",
                altBaslik: "Kibirsiz özgüven",
                aciklama: "İzzet Allah'a, Rasûlüne ve mü'minlere aittir (Münâfikûn 63/8); kulun bunu kendinden değil Allah'tan bilmesi kibri değil özgüveni doğurur (Fâtır 35/10).",
                simge: "bolt.shield",
                adimlar: [
                    VirdAdimi(
                        id: "izzet-kaviyy-aziz",
                        arapca: "يَا قَوِيُّ يَا عَزِيزُ",
                        okunus: "Yâ Kaviyyu yâ Azîz",
                        anlam: "Ey kuvveti sonsuz, ey yenilmez olan!",
                        adet: 33,
                        kaynak: "Şûrâ 42/19",
                        not: "Güç ve izzet Allah'tandır; kul bunu kendinde değil O'nda arar.",
                        zikirID: "vird-kaviyy-aziz"
                    ),
                    VirdAdimi(
                        id: "izzet-gafur-vedud",
                        arapca: "يَا غَفُورُ يَا وَدُودُ",
                        okunus: "Yâ Gafûru yâ Vedûd",
                        anlam: "Ey çok bağışlayan, ey çok seven ve sevilen!",
                        adet: 33,
                        kaynak: "Bürûc 85/14",
                        not: "Güç, bağışlama ve sevgiden ayrılırsa sertliğe döner; ikisi birlikte cemâlî bir izzet verir.",
                        zikirID: "vird-gafur-vedud"
                    ),
                    VirdAdimi(
                        id: "izzet-masaallah",
                        arapca: "مَا شَاءَ اللّٰهُ لَا قُوَّةَ إِلَّا بِاللّٰهِ",
                        okunus: "Mâşâallâh, lâ kuvvete illâ billâh",
                        anlam: "Allah dilemiştir, güç ancak Allah'tandır.",
                        adet: 3,
                        kaynak: "Kehf 18/39",
                        not: "Kibre karşı ölçü: eldeki her başarıyı Allah'a bağlamak.",
                        zikirID: "vird-masaallah"
                    )
                ]
            ),
            VirdBolumu(
                id: "insirah",
                baslik: "İnşirah Kapısı",
                altBaslik: "Mod ve ferahlık",
                aciklama: "İnşirah: göğsün açılması, darlığın ferahlığa dönmesi.",
                simge: "wind",
                adimlar: [
                    VirdAdimi(
                        id: "insirah-rabbishrah",
                        arapca: "رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي وَاحْلُلْ عُقْدَةً مِنْ لِسَانِي يَفْقَهُوا قَوْلِي",
                        okunus: "Rabbişrah lî sadrî, ve yessir lî emrî, vahlul ukdeten min lisânî, yefkahû kavlî",
                        anlam: "Rabbim! Göğsümü genişlet, işimi kolaylaştır, dilimden düğümü çöz ki sözümü anlasınlar.",
                        adet: 3,
                        kaynak: "Tâhâ 20/25-28",
                        not: "Mûsâ'nın (a.s.) duası; dağınıklığa ve tıkanmaya karşı.",
                        zikirID: "vird-rabbishrah"
                    ),
                    VirdAdimi(
                        id: "insirah-basit",
                        arapca: "يَا بَاسِطُ",
                        okunus: "Yâ Bâsıt",
                        anlam: "Ey dilediğine genişlik ve bolluk veren!",
                        adet: 33,
                        kaynak: "",
                        not: "Daralmayı açan isim.",
                        zikirID: "esma-21"
                    ),
                    VirdAdimi(
                        id: "insirah-suresi",
                        arapca: "أَلَمۡ نَشۡرَحۡ لَكَ صَدۡرَكَ وَوَضَعۡنَا عَنكَ وِزۡرَكَ ٱلَّذِيٓ أَنقَضَ ظَهۡرَكَ وَرَفَعۡنَا لَكَ ذِكۡرَكَ فَإِنَّ مَعَ ٱلۡعُسۡرِ يُسۡرًا إِنَّ مَعَ ٱلۡعُسۡرِ يُسۡرٗا فَإِذَا فَرَغۡتَ فَٱنصَبۡ وَإِلَىٰ رَبِّكَ فَٱرۡغَب",
                        okunus: "İnşirah sûresi",
                        anlam: "Göğsün açılması ve güçlükle beraber kolaylık müjdesi.",
                        adet: 7,
                        kaynak: "İnşirah 94",
                        not: "",
                        zikirID: "sure-insirah"
                    )
                ]
            )
        ],
        olcuNotu: "Daralma olursa Kaviyy–Azîz bırakılır, İnşirah ile devam edilir.",
        vakitNotu: "Sabah Kıyâm ve İzzet, çalışmadan önce Fetih, akşam Sekîne ve İnşirah.",
        devamNotu: "Adet değil devam esastır; ölçüyü aşmak yerine her gün aynı yerden sürdürmek tercih edilir."
    )

    static let hepsi: [Vird] = [tesbihat, sabahEzkari, aksamEzkari, ucKapi, sadeIkili, izzetInsirah]

    static func vird(_ id: String) -> Vird? { hepsi.first { $0.id == id } }
}
