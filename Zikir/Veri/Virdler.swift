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
            etiket: "İsm-i a'zam"
        ),
        Zikir(
            id: "vird-kaviyy-metin",
            arapca: "يَا قَوِيُّ يَا مَتِينُ",
            okunus: "Yâ Kaviyyu yâ Metîn",
            anlam: "Ey kuvveti sonsuz, ey sarsılmaz sağlam!",
            hedef: 33,
            kategori: .temel,
            kaynak: "",
            etiket: "Kuvvet ve sebat"
        ),
        Zikir(
            id: "vird-acz-kesel",
            arapca: "اَللّٰهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْعَجْزِ وَالْكَسَلِ",
            okunus: "Allâhümme innî eûzü bike mine'l-aczi ve'l-kesel",
            anlam: "Allah'ım! Acizlikten ve tembellikten sana sığınırım.",
            hedef: 7,
            kategori: .temel,
            kaynak: "Buhârî, Deavât 38; Müslim, Zikir 50",
            etiket: "Tembellikten sığınma"
        ),
        Zikir(
            id: "vird-fettah-alim",
            arapca: "يَا فَتَّاحُ يَا عَلِيمُ",
            okunus: "Yâ Fettâhu yâ Alîm",
            anlam: "Ey kapalı olanı açan, ey her şeyi bilen!",
            hedef: 100,
            kategori: .temel,
            kaynak: "",
            etiket: "Açılış ve kavrayış"
        ),
        Zikir(
            id: "vird-latif-habir",
            arapca: "يَا لَطِيفُ يَا خَبِيرُ",
            okunus: "Yâ Latîfu yâ Habîr",
            anlam: "Ey en ince işleri bilen, ey her şeyden haberdar olan!",
            hedef: 33,
            kategori: .temel,
            kaynak: "",
            etiket: ""
        ),
        Zikir(
            id: "vird-zidni-ilma",
            arapca: "رَبِّ زِدْنِي عِلْمًا",
            okunus: "Rabbi zidnî ilmâ",
            anlam: "Rabbim! İlmimi artır.",
            hedef: 7,
            kategori: .temel,
            kaynak: "Tâhâ 20/114",
            etiket: ""
        ),
        Zikir(
            id: "vird-mukallibe-kulub",
            arapca: "يَا مُقَلِّبَ الْقُلُوبِ ثَبِّتْ قَلْبِي عَلٰى دِينِكَ",
            okunus: "Yâ Mukallibe'l-kulûb, sebbit kalbî alâ dînik",
            anlam: "Ey kalpleri çeviren! Kalbimi dinin üzere sabit kıl.",
            hedef: 1,
            kategori: .temel,
            kaynak: "Tirmizî, Kader 7",
            etiket: "Kapanış duası"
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

    static let hepsi: [Vird] = [ucKapi, sadeIkili]

    static func vird(_ id: String) -> Vird? { hepsi.first { $0.id == id } }
}
