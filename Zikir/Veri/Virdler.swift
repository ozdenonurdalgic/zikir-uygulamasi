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
            id: "vird-entes-selam",
            arapca: "اَللّٰهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ",
            okunus: "Allâhümme ente's-selâmü ve minke's-selâm, tebârekte yâ ze'l-celâli ve'l-ikrâm",
            anlam: "Allah'ım! Selâm sensin, selâmet sendendir. Ey celâl ve ikram sahibi, sen yücesin.",
            hedef: 1,
            kategori: .temel,
            kaynak: "Müslim, Mesâcid 135",
            etiket: "Namaz tesbihatı"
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

    static let hepsi: [Vird] = [tesbihat, ucKapi, sadeIkili]

    static func vird(_ id: String) -> Vird? { hepsi.first { $0.id == id } }
}
