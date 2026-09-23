import Foundation

/// Yerleşik zikir listeleri.
///
/// Kur'ân âyetlerinin Arapça metni, kullanıcının kendi `kuran_arapca` veri
/// dosyasından (Uthmânî imlâ) alınmıştır. Hadis referansları kaynak alanında
/// belirtilmiştir.
enum HazirZikirler {

    /// Namaz tesbihatı ve günlük temel zikirler.
    static let temel: [Zikir] = [
        // Metinsiz sayaç: ekranda yalnızca sayı durur. Aklındaki bir zikri
        // uygulamaya tanıtmadan çekmek isteyene, ya da uygulamayı ilk açtığında
        // boş bir ekranla başlamak isteyene.
        Zikir(
            id: "temel-serbest",
            arapca: "",
            okunus: "Serbest sayaç",
            anlam: "Metinsiz; aklındaki zikri çekersin.",
            hedef: 0,
            kategori: .temel,
            kaynak: "",
            etiket: "Boş ekran"
        ),
        Zikir(
            id: "temel-subhanallah",
            arapca: "سُبْحَانَ اللّٰهِ",
            okunus: "Sübhânallâh",
            anlam: "Allah'ı bütün eksikliklerden tenzih ederim",
            hedef: 33,
            kategori: .temel,
            kaynak: "Müslim, Mesâcid 146",
            etiket: "Namaz tesbihatı",
            icsellestirme: "Bir eksiklik ya da hata fark ettiğin an söyle — kendi kusurunu görüp de bunu Allah'a değil kendi sınırlılığına yorman gerektiğini hatırla."
        ),
        Zikir(
            id: "temel-elhamdulillah",
            arapca: "اَلْحَمْدُ لِلّٰهِ",
            okunus: "Elhamdülillâh",
            anlam: "Hamd, âlemlerin Rabbi Allah'a mahsustur",
            hedef: 33,
            kategori: .temel,
            kaynak: "Müslim, Mesâcid 146",
            etiket: "Namaz tesbihatı",
            icsellestirme: "Soyut 'her şeye şükür' yerine şu an gördüğün, duyduğun ya da hissettiğin tek bir somut şeye bak — bu bende değildi, verildi."
        ),
        Zikir(
            id: "temel-allahuekber",
            arapca: "اَللّٰهُ أَكْبَرُ",
            okunus: "Allâhu ekber",
            anlam: "Allah her şeyden büyüktür",
            hedef: 33,
            kategori: .temel,
            kaynak: "Müslim, Mesâcid 146",
            etiket: "Namaz tesbihatı",
            icsellestirme: "O an seni sıkıştıran şey her ne ise — bir insan, bir korku, bir hesap — zihninde onu küçülttüğünü hayal ederek söyle."
        ),
        Zikir(
            id: "temel-tehlil",
            arapca: "لَا إِلٰهَ إِلَّا اللّٰهُ",
            okunus: "Lâ ilâhe illallâh",
            anlam: "Allah'tan başka ilah yoktur",
            hedef: 100,
            kategori: .temel,
            kaynak: "Tirmizî, Deavât 59",
            etiket: "Kelime-i tevhid",
            icsellestirme: "'Lâ' derken bağlandığın şeyleri (para, onay, kontrol) bir bir aklından geçir ve bırak; 'illallâh' derken tek bir noktaya dönen bir ok gibi kalbine geri gel."
        ),
        Zikir(
            id: "temel-tevhid-tam",
            arapca: "لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيرٌ",
            okunus: "Lâ ilâhe illallâhu vahdehû lâ şerîke leh, lehü'l-mülkü ve lehü'l-hamdü ve hüve alâ külli şey'in kadîr",
            anlam: "Allah birdir, ortağı yoktur. Mülk O'nun, hamd O'nadır; O her şeye kadirdir",
            hedef: 100,
            kategori: .temel,
            kaynak: "Buhârî, Deavât 65",
            etiket: "Günde 100 defa",
            icsellestirme: "Cümleyi tek nefeste geçme; dört parçasını (ortağı yok, mülk O'nun, hamd O'nun, güç O'nun) ayrı ayrı hissederek söyle."
        ),
        Zikir(
            id: "temel-istigfar",
            arapca: "أَسْتَغْفِرُ اللّٰهَ",
            okunus: "Estağfirullâh",
            anlam: "Allah'tan bağışlanma dilerim",
            hedef: 100,
            kategori: .temel,
            kaynak: "Müslim, Zikir 41",
            etiket: "",
            icsellestirme: "Soyut bir 'af dile' değil, bugün yaptığın somut bir hatayı getir aklına; onu söylerken bırakıyormuş gibi söyle."
        ),
        Zikir(
            id: "temel-istigfar-azim",
            arapca: "أَسْتَغْفِرُ اللّٰهَ الْعَظِيمَ",
            okunus: "Estağfirullâhe'l-azîm",
            anlam: "Yüce Allah'tan bağışlanma dilerim",
            hedef: 100,
            kategori: .temel,
            kaynak: "Ebû Dâvûd, Salât 361",
            etiket: "İstiğfar",
            icsellestirme: "Küçük bir pişmanlıkla geçiştirme — 'azîm' kelimesi gerçekten ağırlık hissettiğin bir şeyi getirmeni ister."
        ),
        Zikir(
            id: "temel-istigfar-uzun",
            arapca: "أَسْتَغْفِرُ اللّٰهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ",
            okunus: "Estağfirullâhe'l-azîme ve etûbü ileyh",
            anlam: "Yüce Allah'tan bağışlanma diler, O'na tövbe ederim",
            hedef: 100,
            kategori: .temel,
            kaynak: "Ebû Dâvûd, Vitr 26",
            etiket: "",
            icsellestirme: "Bunu az önceki namazındaki dağınıklığını, eksik huşûunu düşünerek söyle — istiğfar burada namazın kendisine bakar."
        ),
        Zikir(
            id: "temel-salavat",
            arapca: "اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ وَعَلٰى اٰلِ سَيِّدِنَا مُحَمَّدٍ",
            okunus: "Allâhümme salli alâ seyyidinâ Muhammedin ve alâ âli seyyidinâ Muhammed",
            anlam: "Allah'ım! Efendimiz Muhammed'e ve âline salât eyle",
            hedef: 100,
            kategori: .temel,
            kaynak: "Ahzâb 33/56",
            etiket: "Salavât-ı şerife",
            icsellestirme: "Peygamberin (s.a.v.) bildiğin somut bir vasfını (sabrını, yumuşaklığını) hatırlayarak söyle — bu bir isim anmak değil, bir örneği çağırmaktır."
        ),
        Zikir(
            id: "temel-havkale",
            arapca: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ",
            okunus: "Lâ havle velâ kuvvete illâ billâh",
            anlam: "Güç ve kuvvet ancak Allah'ındır",
            hedef: 100,
            kategori: .temel,
            kaynak: "Buhârî, Meğâzî 38",
            etiket: "Cennet hazinelerinden bir hazine",
            icsellestirme: "Elinden gelmeyen, taşıyamadığın bir şeyi bırakma anı bu — zihninde elini açtığını ve yükü bıraktığını canlandır."
        ),
        Zikir(
            id: "temel-hasbunallah",
            arapca: "حَسْبُنَا اللّٰهُ وَنِعْمَ الْوَكِيلُ",
            okunus: "Hasbünallâhu ve ni'me'l-vekîl",
            anlam: "Allah bize yeter, O ne güzel vekildir",
            hedef: 100,
            kategori: .temel,
            kaynak: "Âl-i İmrân 3/173",
            etiket: "",
            icsellestirme: "Endişeni bir vekâlete devrettiğini düşün: iş artık senin elinde değil — taşımaya devam etmene gerek yok."
        ),
        Zikir(
            id: "temel-tesbih-hamd",
            arapca: "سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ",
            okunus: "Sübhânallâhi ve bi-hamdih",
            anlam: "Allah'ı hamd ile tesbih ederim",
            hedef: 100,
            kategori: .temel,
            kaynak: "Müslim, Zikir 28",
            etiket: "Günde 100 defa",
            icsellestirme: "Tenzih ve şükrü art arda söylerken ikisini birbirine bağla: eksiği görmek de nimeti görmek de aynı bakışın iki yüzüdür."
        ),
        Zikir(
            id: "temel-tesbih-azim",
            arapca: "سُبْحَانَ اللّٰهِ الْعَظِيمِ وَبِحَمْدِهِ",
            okunus: "Sübhânallâhi'l-azîmi ve bi-hamdih",
            anlam: "Yüce Allah'ı hamd ile tesbih ederim",
            hedef: 100,
            kategori: .temel,
            kaynak: "Buhârî, Deavât 65",
            etiket: "Dile hafif, mizanda ağır",
            icsellestirme: "'Azîm' kelimesini geçiştirme — bir an dur, gerçekten büyük, kavrayamadığın bir şeyi düşünmeye çalış."
        ),
        Zikir(
            id: "temel-hayy-kayyum",
            arapca: "يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ",
            okunus: "Yâ Hayyu yâ Kayyûm bi-rahmetike estegîs",
            anlam: "Ey Hayy ve Kayyûm olan! Rahmetinle yardım diliyorum",
            hedef: 100,
            kategori: .temel,
            kaynak: "Tirmizî, Deavât 91",
            etiket: "",
            icsellestirme: "Tükendiğini hissettiğin anda çek: kendi gücünle değil, seni ayakta tutanın diriliğiyle durduğunu hatırla."
        ),
        Zikir(
            id: "temel-lafza-celal",
            arapca: "اَللّٰه",
            okunus: "Allah",
            anlam: "Lafza-i celâl — ism-i a'zam",
            hedef: 66,
            kategori: .temel,
            kaynak: "",
            etiket: "Ebced değeri kadar",
            icsellestirme: "Hiçbir sıfat, hiçbir tasvir ekleme — zihninde bir şekle, bir renge bile bağlama; ism-i a'zamın sadeliği tam da budur."
        ),
        Zikir(
            id: "temel-sehadet",
            arapca: "أَشْهَدُ أَنْ لَا إِلٰهَ إِلَّا اللّٰهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ",
            okunus: "Eşhedü en lâ ilâhe illallâh ve eşhedü enne Muhammeden abdühû ve rasûlüh",
            anlam: "Şahitlik ederim ki Allah'tan başka ilah yoktur; Muhammed O'nun kulu ve elçisidir",
            hedef: 100,
            kategori: .temel,
            kaynak: "Müslim, Tahâret 17",
            etiket: "Kelime-i şehâdet",
            icsellestirme: "Bunu bir iddia gibi değil, bir tanıklık gibi söyle — mahkemede yeminli konuşan bir şahit gibi, kendi hayatının şahidi olarak."
        ),
        Zikir(
            id: "temel-subhane-rabbi-ala",
            arapca: "سُبْحَانَ رَبِّيَ الْأَعْلٰى",
            okunus: "Sübhâne rabbiye'l-a'lâ",
            anlam: "Yüce Rabbimi tesbih ederim",
            hedef: 33,
            kategori: .temel,
            kaynak: "Ebû Dâvûd, Salât 147",
            etiket: "Secde tesbihi",
            icsellestirme: "Alnın yerdeyken söyle; söz bedenle birleşsin — küçüklüğünü yalnız dille değil duruşunla da hisset."
        ),
        Zikir(
            id: "temel-subhane-rabbi-azim",
            arapca: "سُبْحَانَ رَبِّيَ الْعَظِيمِ",
            okunus: "Sübhâne rabbiye'l-azîm",
            anlam: "Azametli Rabbimi tesbih ederim",
            hedef: 33,
            kategori: .temel,
            kaynak: "Ebû Dâvûd, Salât 147",
            etiket: "Rükû tesbihi",
            icsellestirme: "Eğilme anının kendisi ismin anlamı olsun — azameti yalnızca sözle değil, rükûun duruşuyla da anlat."
        ),
        Zikir(
            id: "temel-tesbih-tam",
            arapca: "سُبْحَانَ اللّٰهِ وَالْحَمْدُ لِلّٰهِ وَلَا إِلٰهَ إِلَّا اللّٰهُ وَاللّٰهُ أَكْبَرُ",
            okunus: "Sübhânallâhi ve'l-hamdü lillâhi ve lâ ilâhe illallâhu vallâhu ekber",
            anlam: "Bâkiyât-ı sâlihât",
            hedef: 100,
            kategori: .temel,
            kaynak: "Müslim, Zikir 32",
            etiket: "Bâkiyât-ı sâlihât",
            icsellestirme: "Bunu bir günün sonunda, o günün iyi ve kötü anlarını gözden geçirdikten sonra söyle — geriye kalacak olan bu sözlerdir."
        )
    ]

    /// Sabah ve akşam me'sûrâtı.
    static let vakit: [Zikir] = [
        Zikir(
            id: "vakit-ayetelkursi",
            arapca: "ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُۚ لَا تَأۡخُذُهُۥ سِنَةٞ وَلَا نَوۡمٞۚ لَّهُۥ مَا فِي ٱلسَّمَٰوَٰتِ وَمَا فِي ٱلۡأَرۡضِۗ مَن ذَا ٱلَّذِي يَشۡفَعُ عِندَهُۥٓ إِلَّا بِإِذۡنِهِۦۚ يَعۡلَمُ مَا بَيۡنَ أَيۡدِيهِمۡ وَمَا خَلۡفَهُمۡۖ وَلَا يُحِيطُونَ بِشَيۡءٖ مِّنۡ عِلۡمِهِۦٓ إِلَّا بِمَا شَآءَۚ وَسِعَ كُرۡسِيُّهُ ٱلسَّمَٰوَٰتِ وَٱلۡأَرۡضَۖ وَلَا يَـُٔودُهُۥ حِفۡظُهُمَاۚ وَهُوَ ٱلۡعَلِيُّ ٱلۡعَظِيمُ",
            okunus: "Âyetü'l-Kürsî",
            anlam: "Kim sabah akşam okursa Allah'ın korumasındadır",
            hedef: 1,
            kategori: .vakit,
            kaynak: "Bakara 2/255; Nesâî, Amelü'l-yevm 100",
            etiket: "Sabah & Akşam",
            okunusTam: "allâhü lâ ilâhe illâ hû. elḥayyü-lḳayyûm. lâ te'ḫuẕühû sinetüv velâ nevm. lehû mâ fi-ssemâvâti vemâ fi-l'arḍ. men ẕe-lleẕî yeşfe`u `indehû illâ biiẕnih. ya`lemü mâ beyne eydîhim vemâ ḫalfehüm. velâ yüḥîṭûne bişey'im min `ilmihî illâ bimâ şâ'. vesi`a kürsiyyühü-ssemâvâti vel'arḍ. velâ yeûdühû ḥifżuhümâ. vehüve-l`aliyyü-l`ażîm.",
            meal: "Allah, O'ndan başka tanrı olmayan, kendisini uyuklama ve uyku tutmayan, diri, her an yaratıklarını gözetip durandır. Göklerde olan ve yerde olan ancak O'nundur. O'nun izni olmadan katında şefaat edecek kimdir? Onların işlediklerini ve işleyeceklerini bilir, dilediğinden başka ilminden hiçbir şeyi kavrayamazlar. Hükümranlığı gökleri ve yeri kaplamıştır, onların gözetilmesi O'na ağır gelmez. O yücedir, büyüktür.",
            icsellestirme: "Tek bir kelimeye takıl: 'Kayyûm' — hiç uyumayan, seni de uyurken koruyan. Geceye ya da bir işe başlarken oku, kelimenin ağırlığını hisset."
        ),
        Zikir(
            id: "vakit-ihlas",
            arapca: "قُلۡ هُوَ ٱللَّهُ أَحَدٌ ٱللَّهُ ٱلصَّمَدُ لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ وَلَمۡ يَكُن لَّهُۥ كُفُوًا أَحَدُۢ",
            okunus: "İhlâs sûresi",
            anlam: "Kul hüvellâhü ehad…",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
            etiket: "Sabah & Akşam",
            okunusTam: "ḳul hüve-llâhü eḥad. allâhu-ṣṣamed. lem yelid velem yûled. velem yekül lehû küfüven eḥad.",
            meal: "De ki: O Allah bir tektir. Allah her şeyden müstağni ve her şey O'na muhtaçtır. O doğurmamış ve doğmamıştır. Hiçbir şey O'na denk değildir.",
            icsellestirme: "Tevhidi tek cümlede topla: doğurmayan, doğurulmayan, dengi olmayan. Üç kere okurken her seferinde başka bir kelimeye vurgu koy."
        ),
        Zikir(
            id: "vakit-felak",
            arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ مِن شَرِّ مَا خَلَقَ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ وَمِن شَرِّ ٱلنَّفَّـٰثَٰتِ فِي ٱلۡعُقَدِ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ",
            okunus: "Felak sûresi",
            anlam: "Kul eûzü bi-rabbi'l-felak…",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
            etiket: "Sabah & Akşam",
            okunusTam: "ḳul e`ûẕü birabbi-lfeleḳ. min şerri mâ ḫaleḳ. vemin şerri gâsiḳin iẕâ veḳab. vemin şerri-nneffâŝâti fi-l`uḳad. vemin şerri ḥâsidin iẕâ ḥased.",
            meal: "De ki: \"Yaratıkların şerrinden, bastırdığı zaman karanlığın şerrinden, düğümlere nefes eden büyücülerin şerrinden, hased ettiği zaman hasedcilerin şerrinden, tan yerini ağartan Rabbe sığınırım.\" De ki: \"Yaratıkların şerrinden, bastırdığı zaman karanlığın şerrinden, düğümlere nefes eden büyücülerin şerrinden, hased ettiği zaman hasedcilerin şerrinden, tan yerini ağartan Rabbe sığınırım.\" De ki: \"Yaratıkların şerrinden, bastırdığı zaman karanlığın şerrinden, düğümlere nefes eden büyücülerin şerrinden, hased ettiği zaman hasedcilerin şerrinden, tan yerini ağartan Rabbe sığınırım.\" De ki: \"Yaratıkların şerrinden, bastırdığı zaman karanlığın şerrinden, düğümlere nefes eden büyücülerin şerrinden, hased ettiği zaman hasedcilerin şerrinden, tan yerini ağartan Rabbe sığınırım.\" De ki: \"Yaratıkların şerrinden, bastırdığı zaman karanlığın şerrinden, düğümlere nefes eden büyücülerin şerrinden, hased ettiği zaman hasedcilerin şerrinden, tan yerini ağartan Rabbe sığınırım.\"",
            icsellestirme: "Görmediğin bir şerden sığınırken soyut kalma — okurken gerçekten kaygı duyduğun bir şeyi (haset, kötü niyet, karanlık) aklına getir."
        ),
        Zikir(
            id: "vakit-nas",
            arapca: "قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ مَلِكِ ٱلنَّاسِ إِلَٰهِ ٱلنَّاسِ مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ ٱلَّذِي يُوَسۡوِسُ فِي صُدُورِ ٱلنَّاسِ مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ",
            okunus: "Nâs sûresi",
            anlam: "Kul eûzü bi-rabbi'n-nâs…",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 116",
            etiket: "Sabah & Akşam",
            okunusTam: "ḳul e`ûẕü birabbi-nnâs. meliki-nnâs. ilâhi-nnâs. min şerri-lvesvâsi-lḫannâs. elleẕî yüvesvisü fî ṣudûri-nnâs. mine-lcinneti vennâs.",
            meal: "De ki: \"İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.\" De ki: \"İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.\" De ki: \"İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.\" De ki: \"İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.\" De ki: \"İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.\" De ki: \"İnsanlardan ve cinlerden ve insanların gönüllerine vesvese veren o sinsi vesvesecinin şerrinden, insanların Tanrısı, insanların Hükümranı ve insanların Rabbi olan Allah'a sığınırım.\"",
            icsellestirme: "Vesvesenin dıştan değil çoğu zaman içinden geldiğini düşünerek oku — 'içine fısıldayan' o sesi tanı."
        ),
        Zikir(
            id: "vakit-seyyidul-istigfar",
            arapca: "اَللّٰهُمَّ أَنْتَ رَبِّي لَا إِلٰهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلٰى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي، فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ",
            okunus: "Seyyidü'l-istiğfâr",
            anlam: "İstiğfarların efendisi — Allah'ım, sen benim Rabbimsin…",
            hedef: 1,
            kategori: .vakit,
            kaynak: "Buhârî, Deavât 2",
            etiket: "Sabah & Akşam",
            icsellestirme: "Aceleye getirme — cümle cümle, kendi hayatına uyarlayarak oku: 'yaptığım şeyin şerrinden sana sığınırım' derken gerçek bir şeyi düşün."
        ),
        Zikir(
            id: "vakit-bismillahillezi",
            arapca: "بِسْمِ اللّٰهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ",
            okunus: "Bismillâhillezî lâ yedurru mea'smihî şey'ün fi'l-ardı velâ fi's-semâi ve hüve's-semîu'l-alîm",
            anlam: "O Allah'ın adıyla ki, O'nun adı anıldığında yerde ve gökte hiçbir şey zarar veremez",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13",
            etiket: "Sabah & Akşam",
            icsellestirme: "Güne başlarken ya da bir işe girişirken oku — 'hiçbir şey zarar veremez' güvencesini gerçekten hissederek, aceleyle geçme."
        ),
        Zikir(
            id: "vakit-hasbiyallah",
            arapca: "حَسْبِيَ اللّٰهُ لَا إِلٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ",
            okunus: "Hasbiyallâhu lâ ilâhe illâ hû, aleyhi tevekkeltü ve hüve rabbü'l-arşi'l-azîm",
            anlam: "Allah bana yeter, O'ndan başka ilah yoktur; O'na tevekkül ettim",
            hedef: 7,
            kategori: .vakit,
            kaynak: "Tevbe 9/129; Ebû Dâvûd, Edeb 101",
            etiket: "Sabah & Akşam",
            icsellestirme: "Yedi tekrarı geçiştirme; her tekrarda o an seni sıkıştıran farklı bir şeyi düşün, hepsini tek tek O'na bırak."
        ),
        Zikir(
            id: "vakit-raditu",
            arapca: "رَضِيتُ بِاللّٰهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صَلَّى اللّٰهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا",
            okunus: "Radîtü billâhi rabben ve bi'l-islâmi dînen ve bi-Muhammedin (sav) nebiyyâ",
            anlam: "Rab olarak Allah'tan, din olarak İslâm'dan, peygamber olarak Muhammed'den razı oldum",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Ebû Dâvûd, Edeb 101; Tirmizî, Deavât 13",
            etiket: "Sabah & Akşam",
            icsellestirme: "Hoşnutsuzluk duyduğun bir anda oku — razı olmak pasiflik değil, kabul edip yoluna devam edebilmektir."
        ),
        Zikir(
            id: "vakit-afiyet",
            arapca: "اَللّٰهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْاٰخِرَةِ",
            okunus: "Allâhümme innî es'elüke'l-afve ve'l-âfiyete fi'd-dünyâ ve'l-âhirah",
            anlam: "Allah'ım! Dünyada ve âhirette senden af ve âfiyet dilerim",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Ebû Dâvûd, Edeb 101; İbn Mâce, Duâ 5",
            etiket: "Sabah & Akşam",
            icsellestirme: "'Afiyet' yalnızca sağlık değil, her şeyin yolunda gitmesi demek — dünya ve âhireti birlikte iste, birini diğerine feda etme."
        ),
        Zikir(
            id: "vakit-euzu-kelimat",
            arapca: "أَعُوذُ بِكَلِمَاتِ اللّٰهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ",
            okunus: "Eûzü bi-kelimâtillâhi't-tâmmâti min şerri mâ halak",
            anlam: "Yarattıklarının şerrinden Allah'ın eksiksiz kelimelerine sığınırım",
            hedef: 3,
            kategori: .vakit,
            kaynak: "Müslim, Zikir 54",
            etiket: "Akşam",
            icsellestirme: "Yarattıklarının şerrinden sığınırken gördüğün ya da göremediğin bir tehdidi aklına getir — soyut bir formül olarak geçme."
        ),
        Zikir(
            id: "vakit-amenerresulu",
            arapca: "ءَامَنَ ٱلرَّسُولُ بِمَآ أُنزِلَ إِلَيۡهِ مِن رَّبِّهِۦ وَٱلۡمُؤۡمِنُونَۚ كُلٌّ ءَامَنَ بِٱللَّهِ وَمَلَـٰٓئِكَتِهِۦ وَكُتُبِهِۦ وَرُسُلِهِۦ لَا نُفَرِّقُ بَيۡنَ أَحَدٖ مِّن رُّسُلِهِۦۚ وَقَالُواْ سَمِعۡنَا وَأَطَعۡنَاۖ غُفۡرَانَكَ رَبَّنَا وَإِلَيۡكَ ٱلۡمَصِيرُ لَا يُكَلِّفُ ٱللَّهُ نَفۡسًا إِلَّا وُسۡعَهَاۚ لَهَا مَا كَسَبَتۡ وَعَلَيۡهَا مَا ٱكۡتَسَبَتۡۗ رَبَّنَا لَا تُؤَاخِذۡنَآ إِن نَّسِينَآ أَوۡ أَخۡطَأۡنَاۚ رَبَّنَا وَلَا تَحۡمِلۡ عَلَيۡنَآ إِصۡرٗا كَمَا حَمَلۡتَهُۥ عَلَى ٱلَّذِينَ مِن قَبۡلِنَاۚ رَبَّنَا وَلَا تُحَمِّلۡنَا مَا لَا طَاقَةَ لَنَا بِهِۦۖ وَٱعۡفُ عَنَّا وَٱغۡفِرۡ لَنَا وَٱرۡحَمۡنَآۚ أَنتَ مَوۡلَىٰنَا فَٱنصُرۡنَا عَلَى ٱلۡقَوۡمِ ٱلۡكَٰفِرِينَ",
            okunus: "Âmene'r-Resûlü",
            anlam: "Bakara sûresinin son iki âyeti — geceleyin okuyana yeter",
            hedef: 1,
            kategori: .vakit,
            kaynak: "Bakara 2/285-286; Buhârî, Fedâilü'l-Kur'ân 10",
            etiket: "Akşam",
            okunusTam: "âmene-rrasûlü bimâ ünzile ileyhi mir rabbihî velmü'minûn. küllün âmene billâhi vemelâiketihî vekütübihî verusülih. lâ nüferriḳu beyne eḥadim mir rusülih. veḳâlû semi`nâ veeṭa`nâ gufrâneke rabbenâ veileyke-lmeṣîr. lâ yükellifü-llâhü nefsen illâ vus`ahâ. lehâ mâ kesebet ve`aleyhâ me-ktesebet. rabbenâ lâ tüâḫiẕnâ in nesînâ ev aḫṭa'nâ. rabbenâ velâ taḥmil `aleynâ iṣran kemâ ḥameltehû `ale-lleẕîne min ḳablinâ. rabbenâ velâ tüḥammilnâ mâ lâ ṭâḳate lenâ bih. va`fü `annâ. vagfir lenâ. verḥamnâ. ente mevlânâ fenṣurnâ `ale-lḳavmi-lkâfirîn.",
            meal: "Peygamber ve inananlar, ona Rabb'inden indirilene inandı. Hepsi Allah'a, meleklerine, kitaplarına, peygamberlerine inandı. \"Peygamberleri arasından hiçbirini ayırdetmeyiz, işittik, itaat ettik, Rabbimiz! Affını dileriz, dönüş Sanadır\" dediler. Allah kişiye ancak gücünün yeteceği kadar yükler; kazandığı iyilik lehine, ettiği kötülük de aleyhinedir. Rabbimiz! Eğer unutacak veya yanılacak olursak bizi sorumlu tutma. Rabbimiz bizden öncekilere yüklediğin gibi, bize de ağır yük yükleme. Rabbimiz! Bize gücümüzün yetmeyeceği şeyi taşıtma, bizi affet, bizi bağışla, bize acı. Sen Mevlamızsın, kafirlere karşı bize yardım et.",
            icsellestirme: "Gece okumadan önce, o gün taşıyamadığın bir yükü düşün — 'gücümüzün yetmeyeceği bir şey yükleme' derken gerçek bir ağırlığı hatırla."
        ),
        Zikir(
            id: "vakit-asbahna",
            arapca: "أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلّٰهِ وَالْحَمْدُ لِلّٰهِ، لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ",
            okunus: "Asbahnâ ve asbaha'l-mülkü lillâhi ve'l-hamdü lillâh, lâ ilâhe illallâhu vahdehû lâ şerîke leh",
            anlam: "Sabaha erdik, mülk de Allah'ın oldu; hamd Allah'a mahsustur",
            hedef: 1,
            kategori: .vakit,
            kaynak: "Müslim, Zikir 75",
            etiket: "Sabah",
            icsellestirme: "Sabaha çıktığını fark ederek oku — bu basit bir cümle değil, her sabahın kendiliğinden gelmediğinin ikrarı."
        ),
        Zikir(
            id: "vakit-emseyna",
            arapca: "أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلّٰهِ وَالْحَمْدُ لِلّٰهِ، لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ",
            okunus: "Emseynâ ve emse'l-mülkü lillâhi ve'l-hamdü lillâh, lâ ilâhe illallâhu vahdehû lâ şerîke leh",
            anlam: "Akşama erdik, mülk de Allah'ın oldu; hamd Allah'a mahsustur",
            hedef: 1,
            kategori: .vakit,
            kaynak: "Müslim, Zikir 75",
            etiket: "Akşam",
            icsellestirme: "Günün nasıl geçtiğini düşünerek oku — mülk O'nun olduğu için gün sonunda hesap senin değil, teslim ettiğin bir emanetin hesabı."
        ),
        Zikir(
            id: "vakit-tesbih-100",
            arapca: "سُبْحَانَ اللّٰهِ وَبِحَمْدِهِ",
            okunus: "Sübhânallâhi ve bi-hamdih (100)",
            anlam: "Kim sabah akşam yüz defa derse, kimse onunkinden üstün bir amelle gelemez",
            hedef: 100,
            kategori: .vakit,
            kaynak: "Müslim, Zikir 28",
            etiket: "Sabah & Akşam",
            icsellestirme: "Yüz kere derken saymayı unut, ritme bırak — sayıyı sayaç tutuyor, sen yalnızca tekrar et."
        ),
        Zikir(
            id: "vakit-tevhid-100",
            arapca: "لَا إِلٰهَ إِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيرٌ",
            okunus: "Lâ ilâhe illallâhu vahdehû… (100)",
            anlam: "Yüz defa okuyana on köle azadı sevabı yazılır",
            hedef: 100,
            kategori: .vakit,
            kaynak: "Buhârî, Deavât 65",
            etiket: "Sabah & Akşam",
            icsellestirme: "Bunu bir gün içindeki en önemli haberi paylaşır gibi söyle — mülkün ve hamdin O'na ait olduğunu ilan ediyorsun."
        )
    ]

    /// Yerleşik (silinemeyen) zikirlerin tamamı.
    static let hepsi: [Zikir] = temel + EsmaulHusna.hepsi + vakit + Sureler.hepsi + Virdler.zikirler

    static func bul(_ id: String) -> Zikir? { hepsi.first { $0.id == id } }
}
