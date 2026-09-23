import Foundation

/// Kısa sureler — murattal okunuşu **iki dakikanın altında** kalanlar.
///
/// Seçim elle yapılmadı: her sûrenin harekesiz harf sayısı kullanıcının kendi
/// `kuran_arapca.rds` dosyasından sayıldı ve Kur'ân'ın tamamının murattal
/// okunuşu ~27 saat kabul edilerek süreye çevrildi (~3.35 harf/sn).
/// Bu ölçüyle Fâtiha ≈ 42 sn, Kevser ≈ 13 sn çıkıyor — makul.
///
/// Üç metin de kullanıcının kendi dosyalarından üretildi, elle yazılmadı:
/// Arapça `kuran_arapca.rds` (Uthmânî), okunuş `mealler/tr.transliteration.txt`,
/// meal `mealler/tr.diyanet.txt`. Üretici: `arac/sure_uret.py`.
///
/// İhlâs, Felak ve Nâs bu listede yok; onlar `HazirZikirler.vakit` içinde
/// zaten duruyor.
enum Sureler {

    static let hepsi: [Zikir] = [
        Zikir(
            id: "sure-fatiha",
            arapca: "بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ مَٰلِكِ يَوۡمِ ٱلدِّينِ إِيَّاكَ نَعۡبُدُ وَإِيَّاكَ نَسۡتَعِينُ ٱهۡدِنَا ٱلصِّرَٰطَ ٱلۡمُسۡتَقِيمَ صِرَٰطَ ٱلَّذِينَ أَنۡعَمۡتَ عَلَيۡهِمۡ غَيۡرِ ٱلۡمَغۡضُوبِ عَلَيۡهِمۡ وَلَا ٱلضَّآلِّينَ",
            okunus: "Fatiha sûresi",
            anlam: "Açılış · 7 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "1. sûre",
            etiket: "≈42 sn",
            okunusTam: "bismi-llâhi-rraḥmâni-rraḥîm. elḥamdü lillâhi rabbi-l`âlemîn. erraḥmâni-rraḥîm. mâliki yevmi-ddîn. iyyâke na`büdü veiyyâke neste`în. ihdine-ṣṣirâṭa-lmüsteḳîm. ṣirâṭa-lleẕîne en`amte `aleyhim gayri-lmagḍûbi `aleyhim vele-ḍḍâllîn.",
            meal: "Rahman ve Rahim olan Allah'ın adıyla: Hamd, Alemlerin Rabbi Allah'a mahsustur. O Rahman ve Rahim'dir, Din Gününün sahibidir. Ancak Sana kulluk eder ve yalnız Senden yardım dileriz. Bizi doğru yola eriştir. Nimete erdirdiğin kimselerin yoluna; gazaba uğrayanların, ya da sapıtanların yoluna değil.",
            icsellestirme: "Her cümlesi bir yön değiştirir: önce övgü, sonra teslimiyet, sonra istek. 'Yalnız senden yardım isteriz' derken gerçekten tek başına çözemediğin bir şeyi kabul et."
        ),
        Zikir(
            id: "sure-infitar",
            arapca: "إِذَا ٱلسَّمَآءُ ٱنفَطَرَتۡ وَإِذَا ٱلۡكَوَاكِبُ ٱنتَثَرَتۡ وَإِذَا ٱلۡبِحَارُ فُجِّرَتۡ وَإِذَا ٱلۡقُبُورُ بُعۡثِرَتۡ عَلِمَتۡ نَفۡسٞ مَّا قَدَّمَتۡ وَأَخَّرَتۡ يَـٰٓأَيُّهَا ٱلۡإِنسَٰنُ مَا غَرَّكَ بِرَبِّكَ ٱلۡكَرِيمِ ٱلَّذِي خَلَقَكَ فَسَوَّىٰكَ فَعَدَلَكَ فِيٓ أَيِّ صُورَةٖ مَّا شَآءَ رَكَّبَكَ كَلَّا بَلۡ تُكَذِّبُونَ بِٱلدِّينِ وَإِنَّ عَلَيۡكُمۡ لَحَٰفِظِينَ كِرَامٗا كَٰتِبِينَ يَعۡلَمُونَ مَا تَفۡعَلُونَ إِنَّ ٱلۡأَبۡرَارَ لَفِي نَعِيمٖ وَإِنَّ ٱلۡفُجَّارَ لَفِي جَحِيمٖ يَصۡلَوۡنَهَا يَوۡمَ ٱلدِّينِ وَمَا هُمۡ عَنۡهَا بِغَآئِبِينَ وَمَآ أَدۡرَىٰكَ مَا يَوۡمُ ٱلدِّينِ ثُمَّ مَآ أَدۡرَىٰكَ مَا يَوۡمُ ٱلدِّينِ يَوۡمَ لَا تَمۡلِكُ نَفۡسٞ لِّنَفۡسٖ شَيۡـٔٗاۖ وَٱلۡأَمۡرُ يَوۡمَئِذٖ لِّلَّهِ",
            okunus: "İnfitar sûresi",
            anlam: "Yarılmak · 19 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "82. sûre",
            etiket: "≈98 sn",
            okunusTam: "iẕe-ssemâü-nfeṭarat. veiẕe-lkevâkibü-nteŝerat. veiẕe-lbiḥâru füccirat. veiẕe-lḳubûru bü`ŝirat. `alimet nefsüm mâ ḳaddemet veeḫḫarat. yâ eyyühe-l'insânü mâ garrake birabbike-lkerîm. elleẕî ḫaleḳake fesevvâke fe`adelek. fî eyyi ṣûratim mâ şâe rakkebek. kellâ bel tükeẕẕibûne biddîn. veinne `aleyküm leḥâfiżîn. kirâmen kâtibîn. ya`lemûne mâ tef`alûn. inne-l'ebrâra lefî ne`îm. veinne-lfüccâra lefî ceḥîm. yaṣlevnehâ yevme-ddîn. vemâ hüm `anhâ bigâibîn. vemâ edrâke mâ yevmü-ddîn. ŝümme mâ edrâke mâ yevmü-ddîn. yevme lâ temlikü nefsül linefsin şey'â. vel'emru yevmeiẕil lillâh.",
            meal: "Gök yarıldığı zaman, Yıldızlar dağılıp döküldüğü zaman, Denizler kaynaştığı zaman, Kabirlerin içi dışa çıktığı zaman, İnsanoğlu, ne yaptığını ve ne yapmadığını görür. Ey insanoğlu! Seni yaratıp sonra şekil veren, düzenleyen, mütenasip kılan, istediği şekilde seni terkip eden, çok cömert olan Rabbine karşı seni aldatan nedir? Ey insanoğlu! Seni yaratıp sonra şekil veren, düzenleyen, mütenasip kılan, istediği şekilde seni terkip eden, çok cömert olan Rabbine karşı seni aldatan nedir? Ey insanoğlu! Seni yaratıp sonra şekil veren, düzenleyen, mütenasip kılan, istediği şekilde seni terkip eden, çok cömert olan Rabbine karşı seni aldatan nedir? Hayır, hayır; doğrusu siz dini yalanlıyorsunuz. Oysa, yaptıklarınızı bilen değerli yazıcılar sizi gözetlemektedirler. Oysa, yaptıklarınızı bilen değerli yazıcılar sizi gözetlemektedirler. Oysa, yaptıklarınızı bilen değerli yazıcılar sizi gözetlemektedirler. İyiler şüphesiz nimet içindedirler. Allah'ın buyruğundan çıkanlar cehennemdedirler. Din Günü oraya girerler. Oradan bir daha ayrılamazlar. Din gününün ne olduğunu sen nereden bilirsin? Evet, din gününün ne olduğunu nereden bileceksin? O gün, kimsenin kimseye hiçbir fayda sağlamayacağı bir gündür. O gün buyruk, yalnız Allah'ındır.",
            icsellestirme: "Göğün yarılacağı günü hatırlayarak oku — bugün önemsiz sandığın bir kararın o gün nasıl tartılacağını düşün."
        ),
        Zikir(
            id: "sure-tarik",
            arapca: "وَٱلسَّمَآءِ وَٱلطَّارِقِ وَمَآ أَدۡرَىٰكَ مَا ٱلطَّارِقُ ٱلنَّجۡمُ ٱلثَّاقِبُ إِن كُلُّ نَفۡسٖ لَّمَّا عَلَيۡهَا حَافِظٞ فَلۡيَنظُرِ ٱلۡإِنسَٰنُ مِمَّ خُلِقَ خُلِقَ مِن مَّآءٖ دَافِقٖ يَخۡرُجُ مِنۢ بَيۡنِ ٱلصُّلۡبِ وَٱلتَّرَآئِبِ إِنَّهُۥ عَلَىٰ رَجۡعِهِۦ لَقَادِرٞ يَوۡمَ تُبۡلَى ٱلسَّرَآئِرُ فَمَا لَهُۥ مِن قُوَّةٖ وَلَا نَاصِرٖ وَٱلسَّمَآءِ ذَاتِ ٱلرَّجۡعِ وَٱلۡأَرۡضِ ذَاتِ ٱلصَّدۡعِ إِنَّهُۥ لَقَوۡلٞ فَصۡلٞ وَمَا هُوَ بِٱلۡهَزۡلِ إِنَّهُمۡ يَكِيدُونَ كَيۡدٗا وَأَكِيدُ كَيۡدٗا فَمَهِّلِ ٱلۡكَٰفِرِينَ أَمۡهِلۡهُمۡ رُوَيۡدَۢا",
            okunus: "Tarık sûresi",
            anlam: "Gece gelen · 17 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "86. sûre",
            etiket: "≈75 sn",
            okunusTam: "vessemâi veṭṭâriḳ. vemâ edrâke me-ṭṭâriḳ. ennecmü-ŝŝâḳib. in küllü nefsil lemmâ `aleyhâ ḥâfiż. felyenżuri-l'insânü mimme ḫuliḳ. ḫuliḳa mim mâin dâfiḳ. yaḫrucü mim beyni-ṣṣulbi vetterâib. innehû `alâ rac`ihî leḳâdir. yevme tüble-sserâir. femâ lehû min ḳuvvetiv velâ nâṣir. vessemâi ẕâti-rrac`. vel'arḍi ẕâti-ṣṣad`. innehû leḳavlün faṣl. vemâ hüve bilhezl. innehüm yekîdûne keydâ. veekîdü keydâ. femehhili-lkâfirîne emhilhüm ruveydâ.",
            meal: "Göğe ve Tarık'a and olsun; Tarık'ın ne olduğunu sen bilir misin? O, (ışığıyla karanlığı) delen yıldızdır. Üzerinde gözetici olmayan kimse yoktur. Öyleyse insan neden yaratıldığına bir baksın. O, erkek ve kadının beli ile kaburga kemikleri arasından atılagelen bir sudan yaratılmıştır. O, erkek ve kadının beli ile kaburga kemikleri arasından atılagelen bir sudan yaratılmıştır. Şüphesiz Allah, gizliliklerin ortaya çıkacağı gün, insanı tekrar yaratmaya Kadir'dir. Şüphesiz Allah, gizliliklerin ortaya çıkacağı gün, insanı tekrar yaratmaya Kadir'dir. O gün, insanın gücü de, yardımcısı da olmaz. Dönüşlü göğe ve yarılan yeryüzüne and olsun ki, Dönüşlü göğe ve yarılan yeryüzüne and olsun ki, Doğrusu bu Kuran kesin bir sözdür. O, eğlence için değildir. Gerçekten onlar düzen kuruyorlar. Ben de bir düzen kurmaktayım. Sen inkarcılara mehil ver; onlara mukabeleyi biraz geri bırak.",
            icsellestirme: "'Her nefis üzerinde bir gözetleyici var' âyetini düşünerek oku — yalnız olduğunu sandığın bir anı hatırla."
        ),
        Zikir(
            id: "sure-ala",
            arapca: "سَبِّحِ ٱسۡمَ رَبِّكَ ٱلۡأَعۡلَى ٱلَّذِي خَلَقَ فَسَوَّىٰ وَٱلَّذِي قَدَّرَ فَهَدَىٰ وَٱلَّذِيٓ أَخۡرَجَ ٱلۡمَرۡعَىٰ فَجَعَلَهُۥ غُثَآءً أَحۡوَىٰ سَنُقۡرِئُكَ فَلَا تَنسَىٰٓ إِلَّا مَا شَآءَ ٱللَّهُۚ إِنَّهُۥ يَعۡلَمُ ٱلۡجَهۡرَ وَمَا يَخۡفَىٰ وَنُيَسِّرُكَ لِلۡيُسۡرَىٰ فَذَكِّرۡ إِن نَّفَعَتِ ٱلذِّكۡرَىٰ سَيَذَّكَّرُ مَن يَخۡشَىٰ وَيَتَجَنَّبُهَا ٱلۡأَشۡقَى ٱلَّذِي يَصۡلَى ٱلنَّارَ ٱلۡكُبۡرَىٰ ثُمَّ لَا يَمُوتُ فِيهَا وَلَا يَحۡيَىٰ قَدۡ أَفۡلَحَ مَن تَزَكَّىٰ وَذَكَرَ ٱسۡمَ رَبِّهِۦ فَصَلَّىٰ بَلۡ تُؤۡثِرُونَ ٱلۡحَيَوٰةَ ٱلدُّنۡيَا وَٱلۡأٓخِرَةُ خَيۡرٞ وَأَبۡقَىٰٓ إِنَّ هَٰذَا لَفِي ٱلصُّحُفِ ٱلۡأُولَىٰ صُحُفِ إِبۡرَٰهِيمَ وَمُوسَىٰ",
            okunus: "Ala sûresi",
            anlam: "En yüce · 19 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "87. sûre",
            etiket: "≈88 sn",
            okunusTam: "sebbiḥi-sme rabbike-l'a`lâ. elleẕî ḫaleḳa fesevvâ. velleẕî ḳaddera fehedâ. velleẕî aḫrace-lmer`â. fece`alehû guŝâen aḥvâ. senuḳriüke felâ tensâ. illâ mâ şâe-llâh. innehû ya`lemü-lcehra vemâ yaḫfâ. venüyessiruke lilyüsrâ. feẕekkir in nefe`ati-ẕẕikrâ. seyeẕẕekkeru mey yaḫşâ. veyetecennebühe-l'eşḳâ. elleẕî yaṣle-nnâra-lkübrâ. ŝümme lâ yemûtü fîhâ velâ yaḥyâ. ḳad efleḥa men tezekkâ. veẕekera-sme rabbihî feṣallâ. bel tü'ŝirûne-lḥayâte-ddünyâ. vel'âḫiratü ḫayruv veebḳâ. inne hâẕâ lefi-ṣṣuḥufi-l'ûlâ. ṣuḥufi ibrâhîme vemûsâ.",
            meal: "Yüce Rabbinin adını tesbih et. O, yaratıp şekil vermiştir. O, her şeyi ölçüyle yapıp doğru yolu göstermiştir. O, yeşillikler bitirmiştir. Sonra da onları siyah çerçöpe çevirmiştir. Sana Kuran'ı Biz okutacağız ve asla unutmayacaksın; Allah'ın dilediği bundan müstesnadır. Doğrusu açığı da, gizliyi de bilen O'dur. Kolay olanı yapmayı sana kolaylaştırırız. Faydalı olacaksa insanlara öğüt ver. Allah'tan korkan öğüt alacaktır. Bedbaht olan ondan kaçınacaktır. O, en büyük ateşe yaslanacaktır. O, orada ne ölecektir ne de dirilecektir. Arınmış olan, Rabbinin adını anıp namaz kılan, saadete erişecektir. Arınmış olan, Rabbinin adını anıp namaz kılan, saadete erişecektir. Ama sizler dünya hayatını tercih ediyorsunuz. Oysa ahiret daha iyi ve daha bakidir. Doğrusu bu hükümler ilk sahifelerde, İbrahim ve Musa'nın sahifelerinde de vardır. Doğrusu bu hükümler ilk sahifelerde, İbrahim ve Musa'nın sahifelerinde de vardır.",
            icsellestirme: "Kolaylaştırma vaadini düşünerek oku — zorlandığın bir işi, 'sana kolaylaştıracağız' güvencesiyle birlikte hatırla."
        ),
        Zikir(
            id: "sure-gasiye",
            arapca: "هَلۡ أَتَىٰكَ حَدِيثُ ٱلۡغَٰشِيَةِ وُجُوهٞ يَوۡمَئِذٍ خَٰشِعَةٌ عَامِلَةٞ نَّاصِبَةٞ تَصۡلَىٰ نَارًا حَامِيَةٗ تُسۡقَىٰ مِنۡ عَيۡنٍ ءَانِيَةٖ لَّيۡسَ لَهُمۡ طَعَامٌ إِلَّا مِن ضَرِيعٖ لَّا يُسۡمِنُ وَلَا يُغۡنِي مِن جُوعٖ وُجُوهٞ يَوۡمَئِذٖ نَّاعِمَةٞ لِّسَعۡيِهَا رَاضِيَةٞ فِي جَنَّةٍ عَالِيَةٖ لَّا تَسۡمَعُ فِيهَا لَٰغِيَةٗ فِيهَا عَيۡنٞ جَارِيَةٞ فِيهَا سُرُرٞ مَّرۡفُوعَةٞ وَأَكۡوَابٞ مَّوۡضُوعَةٞ وَنَمَارِقُ مَصۡفُوفَةٞ وَزَرَابِيُّ مَبۡثُوثَةٌ أَفَلَا يَنظُرُونَ إِلَى ٱلۡإِبِلِ كَيۡفَ خُلِقَتۡ وَإِلَى ٱلسَّمَآءِ كَيۡفَ رُفِعَتۡ وَإِلَى ٱلۡجِبَالِ كَيۡفَ نُصِبَتۡ وَإِلَى ٱلۡأَرۡضِ كَيۡفَ سُطِحَتۡ فَذَكِّرۡ إِنَّمَآ أَنتَ مُذَكِّرٞ لَّسۡتَ عَلَيۡهِم بِمُصَيۡطِرٍ إِلَّا مَن تَوَلَّىٰ وَكَفَرَ فَيُعَذِّبُهُ ٱللَّهُ ٱلۡعَذَابَ ٱلۡأَكۡبَرَ إِنَّ إِلَيۡنَآ إِيَابَهُمۡ ثُمَّ إِنَّ عَلَيۡنَا حِسَابَهُم",
            okunus: "Gaşiye sûresi",
            anlam: "Kaplayıp büyüyen · 26 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "88. sûre",
            etiket: "≈114 sn",
            okunusTam: "hel etâke ḥadîŝü-lgâşiyeh. vucûhüy yevmeiẕin ḫâşi`ah. `âmiletün nâṣibeh. taṣlâ nâran ḥâmiyeh. tüsḳâ min `aynin âniyeh. leyse lehüm ṭa`âmün illâ min ḍarî`. lâ yüsminü velâ yugnî min cû`. vucûhüy yevmeiẕin nâ`imeh. lisa`yihâ râḍiyeh. fî cennetin `âliyeh. lâ tesme`u fîhâ lâgiyeh. fîhâ `aynün câriyeh. fîhâ sürurum merfû`ah. veekvâbüm mevḍû`ah. venemâriḳu maṣfûfeh. vezerâbiyyü mebŝûŝeh. efelâ yenżurûne ile-l'ibili keyfe ḫuliḳat. veile-ssemâi keyfe rufi`at. veile-lcibâli keyfe nüṣibet. veile-l'arḍi keyfe süṭiḥat. feẕekkir innemâ ente müẕekkir. leste `aleyhim bimüṣayṭir. illâ men tevellâ vekefera. feyü`aẕẕibühü-llâhü-l`aẕâbe-l'ekber. inne ileynâ iyâbehüm. ŝümme inne `aleynâ ḥisâbehüm.",
            meal: "Her şeyi kaplayacak kıyametin haberi sana gelmedi mi? O gün bir takım yüzler zillete bürünmüştür. Zor işler altında bitkin düşmüştür. Yakıcı ateşe yaslanırlar. Kızgın bir kaynaktan içirilirler. Semirtmeyen, açlığı gidermeyen kötü kokulu (kuru) bir dikenden başka yiyecekleri yoktur. Semirtmeyen, açlığı gidermeyen kötü kokulu (kuru) bir dikenden başka yiyecekleri yoktur. İnanmış olanların yüzleri, o gün, pırıl pırıldır. Yaptıklarından hoşnuddurlar. Yüksek bir cennettedirler. Orada boş söz işitmezler. Orada akan kaynak vardır. Orada, yükseltilmiş tahtlar vardır. Yerleştirilmiş kaseler, Sıra sıra yastıklar, Serilmiş, yumuşak tüylü halılar vardır. Bu insanlar, devenin nasıl yaratıldığına, göğün nasıl yükseltildiğine, dağların nasıl dikildiğine, yerin nasıl yayıldığına bir bakmazlar mı? Bu insanlar, devenin nasıl yaratıldığına, göğün nasıl yükseltildiğine, dağların nasıl dikildiğine, yerin nasıl yayıldığına bir bakmazlar mı? Bu insanlar, devenin nasıl yaratıldığına, göğün nasıl yükseltildiğine, dağların nasıl dikildiğine, yerin nasıl yayıldığına bir bakmazlar mı? Bu insanlar, devenin nasıl yaratıldığına, göğün nasıl yükseltildiğine, dağların nasıl dikildiğine, yerin nasıl yayıldığına bir bakmazlar mı? Sen öğüt ver! Esasen sen sadece bir öğütçüsün. Sen, onlara zor kullanacak değilsin. Ama kim yüz çevirir, inkar ederse, Allah onu en büyük azaba uğratır. Ama kim yüz çevirir, inkar ederse, Allah onu en büyük azaba uğratır. Doğrusu onların dönüşü Bize'dir. Şüphesiz sonra hesaplarını görmek de Bize düşmektedir.",
            icsellestirme: "İki karşıt yüzü (o gün kimi zelil, kimi mutmain) zihninde canlandırarak oku — hangi tarafta olmak istediğini düşün."
        ),
        Zikir(
            id: "sure-beled",
            arapca: "لَآ أُقۡسِمُ بِهَٰذَا ٱلۡبَلَدِ وَأَنتَ حِلُّۢ بِهَٰذَا ٱلۡبَلَدِ وَوَالِدٖ وَمَا وَلَدَ لَقَدۡ خَلَقۡنَا ٱلۡإِنسَٰنَ فِي كَبَدٍ أَيَحۡسَبُ أَن لَّن يَقۡدِرَ عَلَيۡهِ أَحَدٞ يَقُولُ أَهۡلَكۡتُ مَالٗا لُّبَدًا أَيَحۡسَبُ أَن لَّمۡ يَرَهُۥٓ أَحَدٌ أَلَمۡ نَجۡعَل لَّهُۥ عَيۡنَيۡنِ وَلِسَانٗا وَشَفَتَيۡنِ وَهَدَيۡنَٰهُ ٱلنَّجۡدَيۡنِ فَلَا ٱقۡتَحَمَ ٱلۡعَقَبَةَ وَمَآ أَدۡرَىٰكَ مَا ٱلۡعَقَبَةُ فَكُّ رَقَبَةٍ أَوۡ إِطۡعَٰمٞ فِي يَوۡمٖ ذِي مَسۡغَبَةٖ يَتِيمٗا ذَا مَقۡرَبَةٍ أَوۡ مِسۡكِينٗا ذَا مَتۡرَبَةٖ ثُمَّ كَانَ مِنَ ٱلَّذِينَ ءَامَنُواْ وَتَوَاصَوۡاْ بِٱلصَّبۡرِ وَتَوَاصَوۡاْ بِٱلۡمَرۡحَمَةِ أُوْلَـٰٓئِكَ أَصۡحَٰبُ ٱلۡمَيۡمَنَةِ وَٱلَّذِينَ كَفَرُواْ بِـَٔايَٰتِنَا هُمۡ أَصۡحَٰبُ ٱلۡمَشۡـَٔمَةِ عَلَيۡهِمۡ نَارٞ مُّؤۡصَدَةُۢ",
            okunus: "Beled sûresi",
            anlam: "Şehir · 20 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "90. sûre",
            etiket: "≈100 sn",
            okunusTam: "lâ uḳsimü bihâẕe-lbeled. veente ḥillüm bihâẕe-lbeled. vevâlidiv vemâ veled. leḳad ḫalaḳne-l'insâne fî kebed. eyaḥsebü el ley yaḳdira `aleyhi eḥad. yeḳûlü ehlektü mâlel lübedâ. eyaḥsebü el lem yerahû eḥad. elem nec`al lehû `ayneyn. velisânev veşefeteyn. vehedeynâhü-nnecdeyn. fele-ḳteḥame-l`aḳabeh. vemâ edrâke me-l`aḳabeh. fekkü raḳabeh. ev iṭ`âmün fî yevmin ẕî mesgabeh. yetîmen ẕâ maḳrabeh. ev miskînen ẕâ metrabeh. ŝümme kâne mine-lleẕîne âmenû vetevâṣav biṣṣabri vetevâṣav bilmerḥameh. ülâike aṣḥâbü-lmeymeneh. velleẕîne keferû biâyâtinâ hüm aṣḥâbü-lmeş'emeh. `aleyhim nârum mü'ṣadeh.",
            meal: "Bu şehre (Mekke'ye) yemin ederim; ki sen bu şehirde oturmuşsun. Bu şehre (Mekke'ye) yemin ederim; ki sen bu şehirde oturmuşsun. Doğurana ve doğurduğuna and olsun ki; İnsanoğlunu, zorluklara katlanacak şekilde yarattık. İnsanoğlu, kendisine kimsenin güç yetiremeyeceğini mi sanıyor? \"Yığın yığın mal tüketmişimdir\" diyor. O, kimsenin kendisini görmediğini mi zannediyor? Biz onun için iki göz, bir dil ve iki dudak var etmedik mi? Biz onun için iki göz, bir dil ve iki dudak var etmedik mi? Biz ona eğri ve doğru iki yolu da göstermedik mi? Ama o, zor geçidi aşmaya girişemedi. O zor geçidin ne olduğunu sen bilir misin? O geçit, bir köle ve esir azadetmek, Yahut, açlık gününde, yakını olan bir öksüzü, yahut toprağa serilmiş bir yoksulu doyurmaktır. Yahut, açlık gününde, yakını olan bir öksüzü, yahut toprağa serilmiş bir yoksulu doyurmaktır. Yahut, açlık gününde, yakını olan bir öksüzü, yahut toprağa serilmiş bir yoksulu doyurmaktır. Sonra, inanıp birbirlerine sabır tavsiye edenlerden, merhametlilerden olmayı tavsiye edenlerden olmaktır. İşte bunlar amel defterleri sağdan verilenlerdir. Ayetlerimizi inkar edenler, işte onlar amel defterleri sollarından verilenlerdir. Onlar her yönden ateşle kapatılacaklardır.",
            icsellestirme: "'İnsanı zorluk içinde yarattık' âyetini düşünerek oku — bugünkü zorluğunu istisna değil, insan olmanın parçası olarak gör."
        ),
        Zikir(
            id: "sure-sems",
            arapca: "وَٱلشَّمۡسِ وَضُحَىٰهَا وَٱلۡقَمَرِ إِذَا تَلَىٰهَا وَٱلنَّهَارِ إِذَا جَلَّىٰهَا وَٱلَّيۡلِ إِذَا يَغۡشَىٰهَا وَٱلسَّمَآءِ وَمَا بَنَىٰهَا وَٱلۡأَرۡضِ وَمَا طَحَىٰهَا وَنَفۡسٖ وَمَا سَوَّىٰهَا فَأَلۡهَمَهَا فُجُورَهَا وَتَقۡوَىٰهَا قَدۡ أَفۡلَحَ مَن زَكَّىٰهَا وَقَدۡ خَابَ مَن دَسَّىٰهَا كَذَّبَتۡ ثَمُودُ بِطَغۡوَىٰهَآ إِذِ ٱنۢبَعَثَ أَشۡقَىٰهَا فَقَالَ لَهُمۡ رَسُولُ ٱللَّهِ نَاقَةَ ٱللَّهِ وَسُقۡيَٰهَا فَكَذَّبُوهُ فَعَقَرُوهَا فَدَمۡدَمَ عَلَيۡهِمۡ رَبُّهُم بِذَنۢبِهِمۡ فَسَوَّىٰهَا وَلَا يَخَافُ عُقۡبَٰهَا",
            okunus: "Şems sûresi",
            anlam: "Güneş · 15 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "91. sûre",
            etiket: "≈75 sn",
            okunusTam: "veşşemsi veḍuḥâhâ. velḳameri iẕâ telâhâ. vennehâri iẕâ cellâhâ. velleyli iẕâ yagşâhâ. vessemâi vemâ benâhâ. vel'arḍi vemâ ṭaḥâhâ. venefsiv vemâ sevvâhâ. feelhemehâ fücûrahâ vetaḳvâhâ. ḳad efleḥa men zekkâhâ. veḳad ḫâbe men dessâhâ. keẕẕebet ŝemûdü biṭagvâhâ. iẕi-mbe`aŝe eşḳâhâ. feḳâle lehüm rasûlü-llâhi nâḳate-llâhi vesuḳyâhâ. fekeẕẕebûhü fe`aḳarûhâ. fedemdeme `aleyhim rabbühüm biẕembihim fesevvâhâ. velâ yeḫâfü `uḳbâhâ.",
            meal: "Güneşe ve onun ışığına, Ardından gelmekte olan aya, Onu ortaya koyan gündüze, Onu bürüyen geceye, Göğe ve onu yapana, Yere ve onu yayana, Kişiye ve onu şekillendirene, Sonra da ona iyilik ve kötülük kabiliyeti verene and olsun ki: Kendini arıtan saadete ermiştir. Kendini fenalıklara gömen kimse de ziyana uğramıştır. Semud milleti, içlerinden en azgını ileri atılınca, azgınlığı yüzünden peygamberleri yalanladı. Semud milleti, içlerinden en azgını ileri atılınca, azgınlığı yüzünden peygamberleri yalanladı. Allah'ın peygamberi onlara, Allah'ın devesini göstermiş ve: \"Allah'ın bu devesine ve onun su hakkına dokunmayın\" demişti. Onu yalanladılar ve deveyi boğazladılar. Bunun üzerine Rableri, suçlarından dolayı onların üzerine katmerli azap indirdi; yerle bir etti onları. Bu işin sonundan O'nun korkusu yoktur.",
            icsellestirme: "'Nefsini arındıran kurtuldu' cümlesini düşünerek oku — bugün nefsini nerede kirlettiğini, nerede arındırdığını gözden geçir."
        ),
        Zikir(
            id: "sure-leyl",
            arapca: "وَٱلَّيۡلِ إِذَا يَغۡشَىٰ وَٱلنَّهَارِ إِذَا تَجَلَّىٰ وَمَا خَلَقَ ٱلذَّكَرَ وَٱلۡأُنثَىٰٓ إِنَّ سَعۡيَكُمۡ لَشَتَّىٰ فَأَمَّا مَنۡ أَعۡطَىٰ وَٱتَّقَىٰ وَصَدَّقَ بِٱلۡحُسۡنَىٰ فَسَنُيَسِّرُهُۥ لِلۡيُسۡرَىٰ وَأَمَّا مَنۢ بَخِلَ وَٱسۡتَغۡنَىٰ وَكَذَّبَ بِٱلۡحُسۡنَىٰ فَسَنُيَسِّرُهُۥ لِلۡعُسۡرَىٰ وَمَا يُغۡنِي عَنۡهُ مَالُهُۥٓ إِذَا تَرَدَّىٰٓ إِنَّ عَلَيۡنَا لَلۡهُدَىٰ وَإِنَّ لَنَا لَلۡأٓخِرَةَ وَٱلۡأُولَىٰ فَأَنذَرۡتُكُمۡ نَارٗا تَلَظَّىٰ لَا يَصۡلَىٰهَآ إِلَّا ٱلۡأَشۡقَى ٱلَّذِي كَذَّبَ وَتَوَلَّىٰ وَسَيُجَنَّبُهَا ٱلۡأَتۡقَى ٱلَّذِي يُؤۡتِي مَالَهُۥ يَتَزَكَّىٰ وَمَا لِأَحَدٍ عِندَهُۥ مِن نِّعۡمَةٖ تُجۡزَىٰٓ إِلَّا ٱبۡتِغَآءَ وَجۡهِ رَبِّهِ ٱلۡأَعۡلَىٰ وَلَسَوۡفَ يَرۡضَىٰ",
            okunus: "Leyl sûresi",
            anlam: "Gece · 21 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "92. sûre",
            etiket: "≈94 sn",
            okunusTam: "velleyli iẕâ yagşâ. vennehâri iẕâ tecellâ. vemâ ḫaleḳa-ẕẕekera vel'ünŝâ. inne sa`yeküm leşettâ. feemmâ men a`ṭâ vetteḳâ. veṣaddeḳa bilḥusnâ. fesenüyessiruhû lilyüsrâ. veemmâ mem beḫile vestagnâ. vekeẕẕebe bilḥusnâ. fesenüyessiruhû lil`usrâ. vemâ yugnî `anhü mâlühû iẕâ teraddâ. inne `aleynâ lelhüdâ. veinne lenâ lel'âḫirate vel'ûlâ. feenẕertüküm nâran teleżżâ. lâ yaṣlâhâ ille-l'eşḳâ. elleẕî keẕẕebe vetevellâ. veseyücennebühe-l'etḳâ. elleẕî yü'tî mâlehû yetezekkâ. vemâ lieḥadin `indehû min ni`metin tüczâ. ille-btigâe vechi rabbihi-l'a`lâ. velesevfe yerḍâ.",
            meal: "Kararıp ortalığı bürüdüğü zaman geceye and olsun. Açılıp aydınlattığı zaman gündüze and olsun. Erkeği ve dişiyi yaratana and olsun ki: Doğrusu sizin çalışmalarınız çeşitlidir. Elinde bulunandan verenin, Allah'a karşı gelmekten sakınanın, en güzel söz olan Allah'ın birliğini doğrulayanın işlerini kolaylaştırırız. Elinde bulunandan verenin, Allah'a karşı gelmekten sakınanın, en güzel söz olan Allah'ın birliğini doğrulayanın işlerini kolaylaştırırız. Elinde bulunandan verenin, Allah'a karşı gelmekten sakınanın, en güzel söz olan Allah'ın birliğini doğrulayanın işlerini kolaylaştırırız. Ama, cimrilik eden, kendini Allah'tan müstağni sayan, en güzel sözü yalanlayan kimsenin güçlüğe uğramasını kolaylaştırırız. Ama, cimrilik eden, kendini Allah'tan müstağni sayan, en güzel sözü yalanlayan kimsenin güçlüğe uğramasını kolaylaştırırız. Ama, cimrilik eden, kendini Allah'tan müstağni sayan, en güzel sözü yalanlayan kimsenin güçlüğe uğramasını kolaylaştırırız. O kimse ölüp ateşe yuvarlandığı zaman, malı ona fayda vermez. Bize düşen sadece doğru yolu göstermektir. Şüphesiz ahiret de, dünya da Bizimdir. Sizi alevler saçan ateşle uyardım; Oraya, yalanlayıp yüz çevirmiş olan o en azgından başkası yaslanmaz. Oraya, yalanlayıp yüz çevirmiş olan o en azgından başkası yaslanmaz. Arınmak için malını veren, en çok sakınan kimse ise ondan uzak tutulur. Arınmak için malını veren, en çok sakınan kimse ise ondan uzak tutulur. O yaptığı iyiliği birinden karşılık görmek için değil, ancak yüce Rabbinin hoşnudluğunu (rızasını) gözeterek yapmıştır. O yaptığı iyiliği birinden karşılık görmek için değil, ancak yüce Rabbinin hoşnudluğunu (rızasını) gözeterek yapmıştır. Elbette kendisi de hoşnut (razı) olacaktır.",
            icsellestirme: "Verdiğin ve vermediğin şeyleri düşünerek oku — kolaylaştırma vaadi burada cömertlikle birlikte geliyor."
        ),
        Zikir(
            id: "sure-duha",
            arapca: "وَٱلضُّحَىٰ وَٱلَّيۡلِ إِذَا سَجَىٰ مَا وَدَّعَكَ رَبُّكَ وَمَا قَلَىٰ وَلَلۡأٓخِرَةُ خَيۡرٞ لَّكَ مِنَ ٱلۡأُولَىٰ وَلَسَوۡفَ يُعۡطِيكَ رَبُّكَ فَتَرۡضَىٰٓ أَلَمۡ يَجِدۡكَ يَتِيمٗا فَـَٔاوَىٰ وَوَجَدَكَ ضَآلّٗا فَهَدَىٰ وَوَجَدَكَ عَآئِلٗا فَأَغۡنَىٰ فَأَمَّا ٱلۡيَتِيمَ فَلَا تَقۡهَرۡ وَأَمَّا ٱلسَّآئِلَ فَلَا تَنۡهَرۡ وَأَمَّا بِنِعۡمَةِ رَبِّكَ فَحَدِّثۡ",
            okunus: "Duha sûresi",
            anlam: "Kuşluk vakti · 11 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "93. sûre",
            etiket: "≈49 sn",
            okunusTam: "veḍḍuḥâ. velleyli iẕâ secâ. mâ vedde`ake rabbüke vemâ ḳalâ. velel'âḫiratü ḫayrul leke mine-l'ûlâ. velesevfe yü`ṭîke rabbüke feterḍâ. elem yecidke yetîmen feâvâ. vevecedeke ḍâllen fehedâ. vevecedeke `âilen feagnâ. feemme-lyetîme felâ taḳher. veemme-ssâile felâ tenher. veemmâ bini`meti rabbike feḥaddiŝ.",
            meal: "Kuşluk vaktine and olsun; Sükun erdiği zaman geceye and olsun ki, Rabbin seni ne bıraktı ve ne de sana darıldı. Doğrusu ahiret senin için dünyadan daha hayırlıdır. Rabbin şüphesiz sana verecek ve sen de hoşnut olacaksın. Seni öksüz bulup da barındırmadı mı? Seni şaşırmış bulup, doğru yola eriştirmedi mi? Seni fakir bulup zenginleştirmedi mi? Öyleyse sakın öksüze kötü muamele etme; Ve sakın bir şey isteyeni azarlama; Yalnızca Rabbinin nimetini anlat.",
            icsellestirme: "Terk edildiğini hissettiğin bir anda oku — bu sûre tam da böyle bir anda, vahiy bir süre kesildiğinde indi."
        ),
        Zikir(
            id: "sure-insirah",
            arapca: "أَلَمۡ نَشۡرَحۡ لَكَ صَدۡرَكَ وَوَضَعۡنَا عَنكَ وِزۡرَكَ ٱلَّذِيٓ أَنقَضَ ظَهۡرَكَ وَرَفَعۡنَا لَكَ ذِكۡرَكَ فَإِنَّ مَعَ ٱلۡعُسۡرِ يُسۡرًا إِنَّ مَعَ ٱلۡعُسۡرِ يُسۡرٗا فَإِذَا فَرَغۡتَ فَٱنصَبۡ وَإِلَىٰ رَبِّكَ فَٱرۡغَب",
            okunus: "İnşirah sûresi",
            anlam: "Açılmak · 8 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "94. sûre",
            etiket: "≈30 sn",
            okunusTam: "elem neşraḥ leke ṣadrak. veveḍa`nâ `anke vizrak. elleẕî enḳaḍa żahrak. verafa`nâ leke ẕikrak. feinne me`a-l`usri yüsrâ. inne me`a-l`usri yüsrâ. feiẕâ feragte fenṣab. veilâ rabbike fergab.",
            meal: "Senin gönlünü açmadık mı? Belini büken yükünü üzerinden almadık mı? Belini büken yükünü üzerinden almadık mı? Senin şanını yükseltmedik mi? Elbette güçlükle beraber şüphesiz bir kolaylık vardır. Gerçekten, güçlükle beraber bir kolaylık vardır. Öyleyse, bir işi bitirince diğerine giriş; Ve ümit edeceğini yalnız Rabbinden iste.",
            icsellestirme: "Göğsün daraldığı bir anda oku — 'güçlükle beraber bir kolaylık var' derken, ikisinin ardı sıra değil aynı anda geldiğini düşün."
        ),
        Zikir(
            id: "sure-tin",
            arapca: "وَٱلتِّينِ وَٱلزَّيۡتُونِ وَطُورِ سِينِينَ وَهَٰذَا ٱلۡبَلَدِ ٱلۡأَمِينِ لَقَدۡ خَلَقۡنَا ٱلۡإِنسَٰنَ فِيٓ أَحۡسَنِ تَقۡوِيمٖ ثُمَّ رَدَدۡنَٰهُ أَسۡفَلَ سَٰفِلِينَ إِلَّا ٱلَّذِينَ ءَامَنُواْ وَعَمِلُواْ ٱلصَّـٰلِحَٰتِ فَلَهُمۡ أَجۡرٌ غَيۡرُ مَمۡنُونٖ فَمَا يُكَذِّبُكَ بَعۡدُ بِٱلدِّينِ أَلَيۡسَ ٱللَّهُ بِأَحۡكَمِ ٱلۡحَٰكِمِينَ",
            okunus: "Tin sûresi",
            anlam: "İncir · 8 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "95. sûre",
            etiket: "≈47 sn",
            okunusTam: "vettîni vezzeytûn. veṭûri sînîn. vehâẕe-lbeledi-l'emîn. leḳad ḫalaḳne-l'insâne fî aḥseni taḳvîm. ŝümme radednâhü esfele sâfilîn. ille-lleẕîne âmenû ve`amilu-ṣṣâliḥâti felehüm ecrun gayru memnûn. femâ yükeẕẕibüke ba`dü biddîn. eleyse-llâhü biaḥkemi-lḥâkimîn.",
            meal: "İncir ve zeytine and olsun, And olsun Sina dağına, And olsun bu güvenli Mekke şehrine ki: Biz insanı en güzel şekilde yarattık, Sonra onu aşağıların en aşağısı kıldık. Yalnız, inanıp yararlı iş işleyenler bunun dışındadır. Onlara kesintisiz ecir vardır. Öyleyken, sana dini yalan saydırtan nedir? Allah, hükmedenlerin en iyi hükmedeni değil midir?",
            icsellestirme: "'En güzel biçimde yarattık' derken kendi bedenini, 'aşağıların aşağısına indirdik' derken düşüşünü düşün — ikisi arasındaki mesafeyi hisset."
        ),
        Zikir(
            id: "sure-alak",
            arapca: "ٱقۡرَأۡ بِٱسۡمِ رَبِّكَ ٱلَّذِي خَلَقَ خَلَقَ ٱلۡإِنسَٰنَ مِنۡ عَلَقٍ ٱقۡرَأۡ وَرَبُّكَ ٱلۡأَكۡرَمُ ٱلَّذِي عَلَّمَ بِٱلۡقَلَمِ عَلَّمَ ٱلۡإِنسَٰنَ مَا لَمۡ يَعۡلَمۡ كَلَّآ إِنَّ ٱلۡإِنسَٰنَ لَيَطۡغَىٰٓ أَن رَّءَاهُ ٱسۡتَغۡنَىٰٓ إِنَّ إِلَىٰ رَبِّكَ ٱلرُّجۡعَىٰٓ أَرَءَيۡتَ ٱلَّذِي يَنۡهَىٰ عَبۡدًا إِذَا صَلَّىٰٓ أَرَءَيۡتَ إِن كَانَ عَلَى ٱلۡهُدَىٰٓ أَوۡ أَمَرَ بِٱلتَّقۡوَىٰٓ أَرَءَيۡتَ إِن كَذَّبَ وَتَوَلَّىٰٓ أَلَمۡ يَعۡلَم بِأَنَّ ٱللَّهَ يَرَىٰ كَلَّا لَئِن لَّمۡ يَنتَهِ لَنَسۡفَعَۢا بِٱلنَّاصِيَةِ نَاصِيَةٖ كَٰذِبَةٍ خَاطِئَةٖ فَلۡيَدۡعُ نَادِيَهُۥ سَنَدۡعُ ٱلزَّبَانِيَةَ كَلَّا لَا تُطِعۡهُ وَٱسۡجُدۡۤ وَٱقۡتَرِب۩",
            okunus: "Alak sûresi",
            anlam: "Kan pıhtısı · 19 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "96. sûre",
            etiket: "≈85 sn",
            okunusTam: "iḳra' bismi rabbike-lleẕî ḫaleḳ. ḫaleḳa-l'insâne min `alaḳ. iḳra' verabbüke-l'ekram. elleẕî `alleme bilḳalem. `alleme-l'insâne mâ lem ya`lem. kellâ inne-l'insâne leyaṭgâ. er raâhü-stagnâ. inne ilâ rabbike-rruc`â. era'eyte-lleẕî yenhâ. `abden iẕâ ṣallâ. era'eyte in kâne `ale-lhüdâ. ev emera bittaḳvâ. era'eyte in keẕẕebe vetevellâ. elem ya`lem bienne-llâhe yerâ. kellâ leil lem yentehi lenesfe`am binnâṣiyeh. nâṣiyetin kâẕibetin ḫâṭieh. felyed`u nâdiyeh. sened`u-zzebâniyeh. kellâ. lâ tüṭi`hü vescüd vaḳterib.",
            meal: "Yaratan Rabbinin adıyla oku! O, insanı pıhtılaşmış kandan (alak'tan) yarattı. Oku! Kalemle öğreten, insana bilmediğini bildiren Rabbin, en büyük kerem sahibidir. Oku! Kalemle öğreten, insana bilmediğini bildiren Rabbin, en büyük kerem sahibidir. Oku! Kalemle öğreten, insana bilmediğini bildiren Rabbin, en büyük kerem sahibidir. Ama, insanoğlu kendini müstağni sayarak azgınlık eder. Ama, insanoğlu kendini müstağni sayarak azgınlık eder. Dönüş şüphesiz Rabbinedir. Sen, namaz kılan kulu bundan menedeni gördün mü? Sen, namaz kılan kulu bundan menedeni gördün mü? Söyle bakalım, o kul doğru yolda giden veya Allah'a karşı gelmekten sakınmayı buyuran bir kimse olsun; veya söyle, yalanlayıp yüz çeviren birisi olsun Söyle bakalım, o kul doğru yolda giden veya Allah'a karşı gelmekten sakınmayı buyuran bir kimse olsun; veya söyle, yalanlayıp yüz çeviren birisi olsun Söyle bakalım, o kul doğru yolda giden veya Allah'a karşı gelmekten sakınmayı buyuran bir kimse olsun; veya söyle, yalanlayıp yüz çeviren birisi olsun Allah'ın her şeyi görmekte olduğunu bilmez mi? Ama bundan vazgeçmezse, and olsun ki, onu perçeminden, Yalancı ve günahkar perçeminden cehenneme sürükleriz. O zaman, kafadarlarını çağırsın, Biz de zebanileri çağıracağız. Sakın ona uyma; sen secde et, Rabbine yaklaş.",
            icsellestirme: "'Oku' emriyle başladığını hatırla — bugün öğrenmekten kaçtığın bir şey varsa, ilk vahyin bu tek kelimeyle geldiğini düşün."
        ),
        Zikir(
            id: "sure-kadir",
            arapca: "إِنَّآ أَنزَلۡنَٰهُ فِي لَيۡلَةِ ٱلۡقَدۡرِ وَمَآ أَدۡرَىٰكَ مَا لَيۡلَةُ ٱلۡقَدۡرِ لَيۡلَةُ ٱلۡقَدۡرِ خَيۡرٞ مِّنۡ أَلۡفِ شَهۡرٖ تَنَزَّلُ ٱلۡمَلَـٰٓئِكَةُ وَٱلرُّوحُ فِيهَا بِإِذۡنِ رَبِّهِم مِّن كُلِّ أَمۡرٖ سَلَٰمٌ هِيَ حَتَّىٰ مَطۡلَعِ ٱلۡفَجۡرِ",
            okunus: "Kadir sûresi",
            anlam: "Kadr  · 5 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "97. sûre",
            etiket: "≈33 sn",
            okunusTam: "innâ enzelnâhü fî leyleti-lḳadr. vemâ edrâke mâ leyletü-lḳadr. leyletü-lḳadri ḫayrum min elfi şehr. tenezzelü-lmelâiketü verrûḥu fîhâ biiẕni rabbihim. min külli emr. selâmün. hiye ḥattâ maṭle`i-lfecr.",
            meal: "Doğrusu, Biz, Kuran'ı kadir gecesinde indirmişizdir. Kadir gecesinin ne olduğunu sen bilir misin? Kadir gecesi bin aydan hayırlıdır. Melekler ve Cebrail o gecede Rablerinin izniyle her türlü iş için inerler. O gece, tan yerinin ağarmasına kadar bir esenliktir.",
            icsellestirme: "Bin aydan hayırlı bir geceyi düşünerek oku — küçük bir anın büyük bir şeye dönüşebileceğini hatırla."
        ),
        Zikir(
            id: "sure-beyyine",
            arapca: "لَمۡ يَكُنِ ٱلَّذِينَ كَفَرُواْ مِنۡ أَهۡلِ ٱلۡكِتَٰبِ وَٱلۡمُشۡرِكِينَ مُنفَكِّينَ حَتَّىٰ تَأۡتِيَهُمُ ٱلۡبَيِّنَةُ رَسُولٞ مِّنَ ٱللَّهِ يَتۡلُواْ صُحُفٗا مُّطَهَّرَةٗ فِيهَا كُتُبٞ قَيِّمَةٞ وَمَا تَفَرَّقَ ٱلَّذِينَ أُوتُواْ ٱلۡكِتَٰبَ إِلَّا مِنۢ بَعۡدِ مَا جَآءَتۡهُمُ ٱلۡبَيِّنَةُ وَمَآ أُمِرُوٓاْ إِلَّا لِيَعۡبُدُواْ ٱللَّهَ مُخۡلِصِينَ لَهُ ٱلدِّينَ حُنَفَآءَ وَيُقِيمُواْ ٱلصَّلَوٰةَ وَيُؤۡتُواْ ٱلزَّكَوٰةَۚ وَذَٰلِكَ دِينُ ٱلۡقَيِّمَةِ إِنَّ ٱلَّذِينَ كَفَرُواْ مِنۡ أَهۡلِ ٱلۡكِتَٰبِ وَٱلۡمُشۡرِكِينَ فِي نَارِ جَهَنَّمَ خَٰلِدِينَ فِيهَآۚ أُوْلَـٰٓئِكَ هُمۡ شَرُّ ٱلۡبَرِيَّةِ إِنَّ ٱلَّذِينَ ءَامَنُواْ وَعَمِلُواْ ٱلصَّـٰلِحَٰتِ أُوْلَـٰٓئِكَ هُمۡ خَيۡرُ ٱلۡبَرِيَّةِ جَزَآؤُهُمۡ عِندَ رَبِّهِمۡ جَنَّـٰتُ عَدۡنٖ تَجۡرِي مِن تَحۡتِهَا ٱلۡأَنۡهَٰرُ خَٰلِدِينَ فِيهَآ أَبَدٗاۖ رَّضِيَ ٱللَّهُ عَنۡهُمۡ وَرَضُواْ عَنۡهُۚ ذَٰلِكَ لِمَنۡ خَشِيَ رَبَّهُۥ",
            okunus: "Beyyine sûresi",
            anlam: "Apaçık delil · 8 âyet · Medenî",
            hedef: 1,
            kategori: .sure,
            kaynak: "98. sûre",
            etiket: "≈119 sn",
            okunusTam: "lem yeküni-lleẕîne keferû min ehli-lkitâbi velmüşrikîne münfekkîne ḥattâ te'tiyehümü-lbeyyineh. rasûlüm mine-llâhi yetlû ṣuḥufem müṭahherah. fîhâ kütübün ḳayyimeh. vemâ teferraḳa-lleẕîne ûtü-lkitâbe illâ mim ba`di mâ câethümü-lbeyyineh. vemâ ümirû illâ liya`büdü-llâhe muḫliṣîne lehü-ddîne ḥunefâe veyüḳîmu-ṣṣalâte veyü'tü-zzekâte veẕâlike dînü-lḳayyimeh. inne-lleẕîne keferû min ehli-lkitâbi velmüşrikîne fî nâri cehenneme ḫâlidîne fîhâ. ülâike hüm şerru-lberiyyeh. inne-lleẕîne âmenû ve`amilu-ṣṣâliḥâti ülâike hüm ḫayru-lberiyyeh. cezâühüm `inde rabbihim cennâtü `adnin tecrî min taḥtihe-l'enhâru ḫâlidîne fîhâ ebedâ. raḍiye-llâhü `anhüm veraḍû `anh. ẕâlike limen ḫaşiye rabbeh.",
            meal: "Kitap ehlinden ve ortak koşanlardan inkarcılar, kendilerine apaçık bir belge, içinde kesin ve en doğru hükümlerin bulunduğu arınmış sahifeleri okuyan, Allah katından bir Peygamber gelene kadar dinlerinden vazgeçecek değillerdi. Kitap ehlinden ve ortak koşanlardan inkarcılar, kendilerine apaçık bir belge, içinde kesin ve en doğru hükümlerin bulunduğu arınmış sahifeleri okuyan, Allah katından bir Peygamber gelene kadar dinlerinden vazgeçecek değillerdi. Kitap ehlinden ve ortak koşanlardan inkarcılar, kendilerine apaçık bir belge, içinde kesin ve en doğru hükümlerin bulunduğu arınmış sahifeleri okuyan, Allah katından bir Peygamber gelene kadar dinlerinden vazgeçecek değillerdi. Ama, kendilerine kitap verilenler, onlara apaçık belge geldikten sonra ayrılığa düştüler. Oysa onlar, doğruya yönelerek, dini yalnız Allah'a has kılarak O'na kulluk etmek, namazı kılmak ve zekatı vermekle emrolunmuşlardı. Dosdoğru olan din de budur. Kitap ehlinden ve ortak koşanlardan inkar edenler, şüphesiz içinde temelli kalacakları cehennem ateşindedirler. İşte bunlar, yaratıkların en kötüsüdürler. Fakat, inanıp yararlı iş işleyenler, işte onlar da, yaratıkların en iyileridirler. Onların Rableri katındaki mükafatı, içinde temelli ve sonsuz kalacakları, içlerinden ırmaklar akan Adn cennetleridir. Allah onlardan razıdır. Onlar da Allah'tan razıdır. Bu, Rabbinden korkan kimseyedir.",
            icsellestirme: "Delil apaçıkken bile inkâr edilebileceğini düşünerek oku — kendi hayatında gördüğün ama görmezden geldiğin bir gerçeği hatırla."
        ),
        Zikir(
            id: "sure-zilzal",
            arapca: "إِذَا زُلۡزِلَتِ ٱلۡأَرۡضُ زِلۡزَالَهَا وَأَخۡرَجَتِ ٱلۡأَرۡضُ أَثۡقَالَهَا وَقَالَ ٱلۡإِنسَٰنُ مَا لَهَا يَوۡمَئِذٖ تُحَدِّثُ أَخۡبَارَهَا بِأَنَّ رَبَّكَ أَوۡحَىٰ لَهَا يَوۡمَئِذٖ يَصۡدُرُ ٱلنَّاسُ أَشۡتَاتٗا لِّيُرَوۡاْ أَعۡمَٰلَهُمۡ فَمَن يَعۡمَلۡ مِثۡقَالَ ذَرَّةٍ خَيۡرٗا يَرَهُۥ وَمَن يَعۡمَلۡ مِثۡقَالَ ذَرَّةٖ شَرّٗا يَرَهُۥ",
            okunus: "Zilzal sûresi",
            anlam: "Deprem · 8 âyet · Medenî",
            hedef: 1,
            kategori: .sure,
            kaynak: "99. sûre",
            etiket: "≈47 sn",
            okunusTam: "iẕâ zülzileti-l'arḍu zilzâlehâ. veaḫraceti-l'arḍu eŝḳâlehâ. veḳâle-l'insânü mâ lehâ. yevmeiẕin tüḥaddiŝü aḫbârahâ. bienne rabbeke evḥâ lehâ. yevmeiẕiy yaṣdüru-nnâsü eştâtel liyürav a`mâlehüm. femey ya`mel miŝḳâle ẕerratin ḫayray yerah. vemey ya`mel miŝḳâle ẕerratin şerray yerah.",
            meal: "Yer dehşetle sarsıldıkça sarsıldığı, yeryüzü ağırlıklarını dışarıya çıkardığı ve insanın: \"Buna ne oluyor?\" dediği zaman; Yer dehşetle sarsıldıkça sarsıldığı, yeryüzü ağırlıklarını dışarıya çıkardığı ve insanın: \"Buna ne oluyor?\" dediği zaman; Yer dehşetle sarsıldıkça sarsıldığı, yeryüzü ağırlıklarını dışarıya çıkardığı ve insanın: \"Buna ne oluyor?\" dediği zaman; İşte o gün, yer, Rabbinin ona vahyetmesiyle kendi haberlerini anlatır. İşte o gün, yer, Rabbinin ona vahyetmesiyle kendi haberlerini anlatır. O gün insanlar işlerinin kendilerine gösterilmesi için bölük bölük dönerler. Kim zerre kadar iyilik yapmışsa onu görür. Kim de zerre kadar kötülük yapmışsa onu görür.",
            icsellestirme: "Zerre kadar iyilik ve kötülüğün bile görüleceğini düşünerek oku — küçük gördüğün bir davranışını hatırla."
        ),
        Zikir(
            id: "sure-adiyat",
            arapca: "وَٱلۡعَٰدِيَٰتِ ضَبۡحٗا فَٱلۡمُورِيَٰتِ قَدۡحٗا فَٱلۡمُغِيرَٰتِ صُبۡحٗا فَأَثَرۡنَ بِهِۦ نَقۡعٗا فَوَسَطۡنَ بِهِۦ جَمۡعًا إِنَّ ٱلۡإِنسَٰنَ لِرَبِّهِۦ لَكَنُودٞ وَإِنَّهُۥ عَلَىٰ ذَٰلِكَ لَشَهِيدٞ وَإِنَّهُۥ لِحُبِّ ٱلۡخَيۡرِ لَشَدِيدٌ ۞أَفَلَا يَعۡلَمُ إِذَا بُعۡثِرَ مَا فِي ٱلۡقُبُورِ وَحُصِّلَ مَا فِي ٱلصُّدُورِ إِنَّ رَبَّهُم بِهِمۡ يَوۡمَئِذٖ لَّخَبِيرُۢ",
            okunus: "Adiyat sûresi",
            anlam: "Hızlı koşan atlar · 11 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "100. sûre",
            etiket: "≈49 sn",
            okunusTam: "vel`âdiyâti ḍabḥâ. felmûriyâti ḳadḥâ. felmügîrâti ṣubḥâ. feeŝerne bihî naḳ`â. fevesaṭne bihî cem`â. inne-l'insâne lirabbihî lekenûd. veinnehû `alâ ẕâlike leşehîd. veinnehû liḥubbi-lḫayri leşedîd. efelâ ya`lemü iẕâ bü`ŝira mâ fi-lḳubûr. veḥuṣṣile mâ fi-ṣṣudûr. inne rabbehüm bihim yevmeiẕil leḫabîr.",
            meal: "And olsun Allah yolunda koştukça koşanlara; And olsun kıvılcımlar saçanlara; Sabah sabah akına çıkanlara; Ve tozu dumana katanlara; Düşman topluluğunun içine dalanlara ki: İnsan gerçekten Rabbine karşı pek nankördür. Doğrusu kendisi de bunların hepsine şahittir. Gerçekten mala da pek düşkündür. İnsan, kabirlerde bulunanların çıkarılacağı ve kalblerde olanların ortaya konulacağı bir zamanın geleceğini bilmez mi? İnsan, kabirlerde bulunanların çıkarılacağı ve kalblerde olanların ortaya konulacağı bir zamanın geleceğini bilmez mi? Doğrusu Rableri o gün onların her şeyinden haberdardır.",
            icsellestirme: "İnsanın nankörlüğünü düşünerek oku — sahip olduğun bir şeyi ne kadar sahiplendiğini fark et."
        ),
        Zikir(
            id: "sure-karia",
            arapca: "ٱلۡقَارِعَةُ مَا ٱلۡقَارِعَةُ وَمَآ أَدۡرَىٰكَ مَا ٱلۡقَارِعَةُ يَوۡمَ يَكُونُ ٱلنَّاسُ كَٱلۡفَرَاشِ ٱلۡمَبۡثُوثِ وَتَكُونُ ٱلۡجِبَالُ كَٱلۡعِهۡنِ ٱلۡمَنفُوشِ فَأَمَّا مَن ثَقُلَتۡ مَوَٰزِينُهُۥ فَهُوَ فِي عِيشَةٖ رَّاضِيَةٖ وَأَمَّا مَنۡ خَفَّتۡ مَوَٰزِينُهُۥ فَأُمُّهُۥ هَاوِيَةٞ وَمَآ أَدۡرَىٰكَ مَا هِيَهۡ نَارٌ حَامِيَةُۢ",
            okunus: "Karia sûresi",
            anlam: "Çarpan · 11 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "101. sûre",
            etiket: "≈47 sn",
            okunusTam: "elḳâri`ah. me-lḳâri`ah. vemâ edrâke me-lḳâri`ah. yevme yekûnü-nnâsü kelferâşi-lmebŝûŝ. vetekûnü-lcibâlü kel`ihni-lmenfûş. feemmâ men ŝeḳulet mevâzînüh. fehüve fî `îşetir râḍiyeh. veemmâ men ḫaffet mevâzînüh. feümmühû hâviyeh. vemâ edrâke mâ hiyeh. nârun ḥâmiyeh.",
            meal: "Gürültü koparacak olan Nedir o gürültü koparacak olan? O gürültü koparacak olanın ne olduğunu sen bilir misin? O gün insanlar, ateş etrafında çırpınıp dökülen pervaneye dönecekler. Dağlar, atılmış renkli yüne benzeyecekler. Ama tartıları ağır gelen kimse hoş bir hayat içinde olacaktır. Ama tartıları ağır gelen kimse hoş bir hayat içinde olacaktır. Tartıları hafif gelenler ise, Onların yeri bir çukurdur. O çukurun ne olduğunu sen bilir misin? O, kızgın bir ateştir.",
            icsellestirme: "Tartının hafif ya da ağır gelmesini düşünerek oku — bugünün terazisine ne koyduğunu gözden geçir."
        ),
        Zikir(
            id: "sure-tekasur",
            arapca: "أَلۡهَىٰكُمُ ٱلتَّكَاثُرُ حَتَّىٰ زُرۡتُمُ ٱلۡمَقَابِرَ كَلَّا سَوۡفَ تَعۡلَمُونَ ثُمَّ كَلَّا سَوۡفَ تَعۡلَمُونَ كَلَّا لَوۡ تَعۡلَمُونَ عِلۡمَ ٱلۡيَقِينِ لَتَرَوُنَّ ٱلۡجَحِيمَ ثُمَّ لَتَرَوُنَّهَا عَيۡنَ ٱلۡيَقِينِ ثُمَّ لَتُسۡـَٔلُنَّ يَوۡمَئِذٍ عَنِ ٱلنَّعِيمِ",
            okunus: "Tekasür sûresi",
            anlam: "Çoklukla övünmek · 8 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "102. sûre",
            etiket: "≈36 sn",
            okunusTam: "elhâkümü-ttekâŝür. ḥattâ zürtümü-lmeḳâbir. kellâ sevfe ta`lemûn. ŝümme kellâ sevfe ta`lemûn. kellâ lev ta`lemûne `ilme-lyeḳîn. leteravunne-lceḥîm. ŝümme leteravunnehâ `ayne-lyeḳîn. ŝümme letüs'elünne yevmeiẕin `ani-nne`îm.",
            meal: "Çoğunluk olmak iddianız sizi o kadar meşgul etti ki, mezarları ziyaretle oradakileri de sayacak kadar oldunuz. Çoğunluk olmak iddianız sizi o kadar meşgul etti ki, mezarları ziyaretle oradakileri de sayacak kadar oldunuz. Hayır; öyle olmayın; yakında bileceksiniz. Hayır; gözünüzü açın; yakında bileceksiniz. Dikkat edin, şayet yaptığınızın sonucunu kesin olarak bir bilseniz! And olsun ki, cehennemi göreceksiniz. And olsun ki, onu gözünüzle kesin olarak göreceksiniz. Sonra o gün, size verilmiş olan her nimetten sorguya çekileceksiniz.",
            icsellestirme: "Neyle övündüğünü düşünerek oku — çoklukla oyalanmanın mezara kadar sürebileceğini hatırlatıyor."
        ),
        Zikir(
            id: "sure-asr",
            arapca: "وَٱلۡعَصۡرِ إِنَّ ٱلۡإِنسَٰنَ لَفِي خُسۡرٍ إِلَّا ٱلَّذِينَ ءَامَنُواْ وَعَمِلُواْ ٱلصَّـٰلِحَٰتِ وَتَوَاصَوۡاْ بِٱلۡحَقِّ وَتَوَاصَوۡاْ بِٱلصَّبۡرِ",
            okunus: "Asr sûresi",
            anlam: "İkindi vakti · 3 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "103. sûre",
            etiket: "≈21 sn",
            okunusTam: "vel`aṣr. inne-l'insâne lefî ḫusr. ille-lleẕîne âmenû ve`amilu-ṣṣâliḥâti vetevâṣav bilḥaḳḳi vetevâṣav biṣṣabr.",
            meal: "İkindi vaktine (Asra; çağa) and olsun ki, İnsan hiç şüphesiz hüsran içindedir. Ancak inanıp yararlı iş işleyenler, birbirlerine gerçeği tavsiye edenler ve sabırlı olmayı tavsiye edenler bunun dışındadır.",
            icsellestirme: "Zamanın kendisinin bir yemin konusu olduğunu düşünerek oku — bugünü nasıl geçirdiğini bir kez daha gözden geçir."
        ),
        Zikir(
            id: "sure-humeze",
            arapca: "وَيۡلٞ لِّكُلِّ هُمَزَةٖ لُّمَزَةٍ ٱلَّذِي جَمَعَ مَالٗا وَعَدَّدَهُۥ يَحۡسَبُ أَنَّ مَالَهُۥٓ أَخۡلَدَهُۥ كَلَّاۖ لَيُنۢبَذَنَّ فِي ٱلۡحُطَمَةِ وَمَآ أَدۡرَىٰكَ مَا ٱلۡحُطَمَةُ نَارُ ٱللَّهِ ٱلۡمُوقَدَةُ ٱلَّتِي تَطَّلِعُ عَلَى ٱلۡأَفۡـِٔدَةِ إِنَّهَا عَلَيۡهِم مُّؤۡصَدَةٞ فِي عَمَدٖ مُّمَدَّدَةِۭ",
            okunus: "Hümeze sûresi",
            anlam: "İnsanları arkadan çekiştiren · 9 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "104. sûre",
            etiket: "≈40 sn",
            okunusTam: "veylül likülli hümezetil lümezeh. elleẕî ceme`a mâlev ve`addedeh. yaḥsebü enne mâlehû aḫledeh. kellâ leyümbeẕenne fi-lḥuṭameh. vemâ edrâke me-lḥuṭameh. nâru-llâhi-lmûḳadeh. elletî teṭṭali`u `ale-l'ef'ideh. innehâ `aleyhim mü'ṣadeh. fî `amedim mümeddedeh.",
            meal: "Mal toplayarak onu tekrar tekrar sayan, diliyle çekiştirip alay eden kimsenin vay haline! Mal toplayarak onu tekrar tekrar sayan, diliyle çekiştirip alay eden kimsenin vay haline! Malının kendisini ölümsüz kılacağını sanır. Hayır; o, and olsun ki, Hutame'ye atılacaktır. Hutame'nin ne olduğunu sen bilir misin? O, yüreklere çökecek olan, Allah'ın tutuşturulmuş ateşidir. O, yüreklere çökecek olan, Allah'ın tutuşturulmuş ateşidir. Onlar, uzun sütunlar arasında, her yönden o ateşle kapatılmışlardır. Onlar, uzun sütunlar arasında, her yönden o ateşle kapatılmışlardır.",
            icsellestirme: "Dedikodu ettiğin ya da maruz kaldığın bir anı düşünerek oku — mal biriktirmeyi de aynı sûre aynı kefeye koyuyor."
        ),
        Zikir(
            id: "sure-fil",
            arapca: "أَلَمۡ تَرَ كَيۡفَ فَعَلَ رَبُّكَ بِأَصۡحَٰبِ ٱلۡفِيلِ أَلَمۡ يَجۡعَلۡ كَيۡدَهُمۡ فِي تَضۡلِيلٖ وَأَرۡسَلَ عَلَيۡهِمۡ طَيۡرًا أَبَابِيلَ تَرۡمِيهِم بِحِجَارَةٖ مِّن سِجِّيلٖ فَجَعَلَهُمۡ كَعَصۡفٖ مَّأۡكُولِۭ",
            okunus: "Fil sûresi",
            anlam: "Fil · 5 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "105. sûre",
            etiket: "≈29 sn",
            okunusTam: "elem tera keyfe fe`ale rabbüke biaṣḥâbi-lfîl. elem yec`al keydehüm fî taḍlîl. veersele `aleyhim ṭayran ebâbîl. termîhim biḥicâratim min siccîl. fece`alehüm ke`aṣfim me'kûl.",
            meal: "Fil sahiplerine Rabbinin ne ettiğini görmedin mi? Onların düzenlerini boşa çıkarmadı mı? Onların üzerine, sert taşlar atan sürülerle kuşlar gönderdi. Onların üzerine, sert taşlar atan sürülerle kuşlar gönderdi. Sonunda onları, yenilmiş ekin gibi yaptı.",
            icsellestirme: "Büyük bir gücün nasıl küçük bir şeyle durdurulduğunu düşünerek oku — karşındaki 'büyük' görünen şeyi yeniden ölçeklendir."
        ),
        Zikir(
            id: "sure-kureys",
            arapca: "لِإِيلَٰفِ قُرَيۡشٍ إِۦلَٰفِهِمۡ رِحۡلَةَ ٱلشِّتَآءِ وَٱلصَّيۡفِ فَلۡيَعۡبُدُواْ رَبَّ هَٰذَا ٱلۡبَيۡتِ ٱلَّذِيٓ أَطۡعَمَهُم مِّن جُوعٖ وَءَامَنَهُم مِّنۡ خَوۡفِۭ",
            okunus: "Kureyş sûresi",
            anlam: "Qüreyş · 4 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "106. sûre",
            etiket: "≈22 sn",
            okunusTam: "liîlâfi ḳurayş. îlâfihim riḥlete-şşitâi veṣṣayf. felya`büdû rabbe hâẕe-lbeyt. elleẕî aṭ`amehüm min cû`iv veâmenehüm min ḫavf.",
            meal: "Kureyş kabilesinin yaz ve kış yolculuklarında uzlaşması ve anlaşması sağlanmıştır. Kureyş kabilesinin yaz ve kış yolculuklarında uzlaşması ve anlaşması sağlanmıştır. Öyleyse kendilerini açken doyuran ve korku içindeyken güven veren bu Ev'in (Kabe'nin) Rabbine kulluk etsinler. Öyleyse kendilerini açken doyuran ve korku içindeyken güven veren bu Ev'in (Kabe'nin) Rabbine kulluk etsinler.",
            icsellestirme: "Güvenlik ve rızkın verildiğini düşünerek oku — bugün fark etmeden yararlandığın bir güvenliği say."
        ),
        Zikir(
            id: "sure-maun",
            arapca: "أَرَءَيۡتَ ٱلَّذِي يُكَذِّبُ بِٱلدِّينِ فَذَٰلِكَ ٱلَّذِي يَدُعُّ ٱلۡيَتِيمَ وَلَا يَحُضُّ عَلَىٰ طَعَامِ ٱلۡمِسۡكِينِ فَوَيۡلٞ لِّلۡمُصَلِّينَ ٱلَّذِينَ هُمۡ عَن صَلَاتِهِمۡ سَاهُونَ ٱلَّذِينَ هُمۡ يُرَآءُونَ وَيَمۡنَعُونَ ٱلۡمَاعُونَ",
            okunus: "Maun sûresi",
            anlam: "Yardım ve zekât · 7 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "107. sûre",
            etiket: "≈34 sn",
            okunusTam: "era'eyte-lleẕî yükeẕẕibü biddîn. feẕâlike-lleẕî yedü``u-lyetîm. velâ yeḥuḍḍu `alâ ṭa`âmi-lmiskîn. feveylül lilmüṣallîn. elleẕîne hüm `an ṣalâtihim sâhûn. elleẕîne hüm yürâûn. veyemne`ûne-lmâ`ûn.",
            meal: "Dini yalan sayanı gördün mü? Öksüzü kakıştıran, yoksulu doyurmaya yanaşmayan kimse işte odur. Öksüzü kakıştıran, yoksulu doyurmaya yanaşmayan kimse işte odur. Vay o namaz kılanların haline ki: Onlar kıldıkları namazdan gafildirler. Onlar gösteriş yaparlar. Onlar basit şeyleri dahi vermezler.",
            icsellestirme: "Namazından gafil olanları düşünerek oku — namazının seni nasıl etkilediğini, komşuna nasıl davrandığını birlikte düşün."
        ),
        Zikir(
            id: "sure-kevser",
            arapca: "إِنَّآ أَعۡطَيۡنَٰكَ ٱلۡكَوۡثَرَ فَصَلِّ لِرَبِّكَ وَٱنۡحَرۡ إِنَّ شَانِئَكَ هُوَ ٱلۡأَبۡتَرُ",
            okunus: "Kevser sûresi",
            anlam: "Bereket · 3 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "108. sûre",
            etiket: "≈13 sn",
            okunusTam: "innâ a`ṭaynâke-lkevŝer. feṣalli lirabbike venḥar. inne şânieke hüve-l'ebter.",
            meal: "Doğrusu sana pek çok nimet vermişizdir. Öyleyse Rabbin için namaz kıl, kurban kes. Doğrusu adı sanı ortadan kalkacak olan, sana kin tutan kimsedir.",
            icsellestirme: "Kaybettiğini sandığın bir şeyi düşünerek oku — bereket çokluk değil, azalmayan şeydir."
        ),
        Zikir(
            id: "sure-kafirun",
            arapca: "قُلۡ يَـٰٓأَيُّهَا ٱلۡكَٰفِرُونَ لَآ أَعۡبُدُ مَا تَعۡبُدُونَ وَلَآ أَنتُمۡ عَٰبِدُونَ مَآ أَعۡبُدُ وَلَآ أَنَا۠ عَابِدٞ مَّا عَبَدتُّمۡ وَلَآ أَنتُمۡ عَٰبِدُونَ مَآ أَعۡبُدُ لَكُمۡ دِينُكُمۡ وَلِيَ دِينِ",
            okunus: "Kafirun sûresi",
            anlam: "İnkârcılar · 6 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "109. sûre",
            etiket: "≈28 sn",
            okunusTam: "ḳul yâ eyyühe-lkâfirûn. lâ a`büdü mâ ta`büdûn. velâ entüm `âbidûne mâ a`büd. velâ ene `âbidüm mâ `abettüm. velâ entüm `âbidûne mâ a`büd. leküm dînüküm veliye dîn.",
            meal: "De ki: \"Ey inkarcılar!\" \"Ben sizin taptıklarınıza tapmam.\" \"Benim taptığıma da sizler tapmazsınız.\" \"Ben de sizin taptığınıza tapacak değilim.\" \"Benim taptığıma da sizler tapmıyorsunuz.\" \"Sizin dininiz size, benim dinim banadır.\"",
            icsellestirme: "Neye net bir 'hayır' demen gerektiği anları düşünerek oku — bu sûre tartışmaz, sınır çizer."
        ),
        Zikir(
            id: "sure-nasr",
            arapca: "إِذَا جَآءَ نَصۡرُ ٱللَّهِ وَٱلۡفَتۡحُ وَرَأَيۡتَ ٱلنَّاسَ يَدۡخُلُونَ فِي دِينِ ٱللَّهِ أَفۡوَاجٗا فَسَبِّحۡ بِحَمۡدِ رَبِّكَ وَٱسۡتَغۡفِرۡهُۚ إِنَّهُۥ كَانَ تَوَّابَۢا",
            okunus: "Nasr sûresi",
            anlam: "Yardım · 3 âyet · Medenî",
            hedef: 1,
            kategori: .sure,
            kaynak: "110. sûre",
            etiket: "≈24 sn",
            okunusTam: "iẕâ câe naṣru-llâhi velfetḥ. veraeyte-nnâse yedḫulûne fî dîni-llâhi efvâcâ. fesebbiḥ biḥamdi rabbike vestagfirh. innehû kâne tevvâbâ.",
            meal: "Allah'ın yardımı ve zafer günü gelip, insanların Allah'ın dinine akın akın girdiklerini görünce, Rabbini överek tesbih et; O'ndan bağışlama dile, çünkü O, tevbeleri daima kabul edendir. Allah'ın yardımı ve zafer günü gelip, insanların Allah'ın dinine akın akın girdiklerini görünce, Rabbini överek tesbih et; O'ndan bağışlama dile, çünkü O, tevbeleri daima kabul edendir. Allah'ın yardımı ve zafer günü gelip, insanların Allah'ın dinine akın akın girdiklerini görünce, Rabbini överek tesbih et; O'ndan bağışlama dile, çünkü O, tevbeleri daima kabul edendir.",
            icsellestirme: "Bir işin bittiğini hissettiğin an oku — bittiğinde yapılacak şey tesbih ve istiğfardır, zafer kutlaması değil."
        ),
        Zikir(
            id: "sure-tebbet",
            arapca: "تَبَّتۡ يَدَآ أَبِي لَهَبٖ وَتَبَّ مَآ أَغۡنَىٰ عَنۡهُ مَالُهُۥ وَمَا كَسَبَ سَيَصۡلَىٰ نَارٗا ذَاتَ لَهَبٖ وَٱمۡرَأَتُهُۥ حَمَّالَةَ ٱلۡحَطَبِ فِي جِيدِهَا حَبۡلٞ مِّن مَّسَدِۭ",
            okunus: "Tebbet sûresi",
            anlam: "Kurusun · 5 âyet · Mekkî",
            hedef: 1,
            kategori: .sure,
            kaynak: "111. sûre",
            etiket: "≈24 sn",
            okunusTam: "tebbet yedâ ebî lehebiv vetebb. mâ agnâ `anhü mâlühû vemâ keseb. seyaṣlâ nâran ẕâte leheb. vemraetüh. ḥammâlete-lḥaṭab. fî cîdihâ ḥablüm mim mesed.",
            meal: "Ebu Leheb'in elleri kurusun; kurudu da! Malı ve kazandığı kendisine fayda vermedi. Alevli ateşe yaslanacaktır. Karısı da, boynunda bir ip olduğu halde ona odun taşıyacaktır. Karısı da, boynunda bir ip olduğu halde ona odun taşıyacaktır.",
            icsellestirme: "Kibrin ve inadın sonunu düşünerek oku — gücün kendisinin bile hiçbir şeye yaramadığı bir örnek bu."
        )
    ]
}
