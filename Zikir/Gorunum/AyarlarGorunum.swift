import SwiftUI
import Foundation
import UniformTypeIdentifiers

struct AyarlarGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @ObservedObject private var haptik = Haptik.paylasilan
    @State private var sifirlaSorusu = false
    @State private var istatistikSilSorusu = false
    @State private var sonSesOnizleme = Date.distantPast

    // Yedekleme
    @State private var paylasilanYedek: PaylasilanDosya?
    @State private var yedekSeciciAcik = false
    @State private var bekleyenYedek: Data?
    @State private var bekleyenOzet: ZikirDepo.YedekOzeti?
    @State private var yedekHatasi: String?

    var body: some View {
        Form {
            Group {
                saymaBolumu
                titresimBolumu
                sesBolumu
                gorunumBolumu
                hatirlatmaBolumu
                veriBolumu
                hakkindaBolumu
        
            }
            .temaliSatir(tema)
        }
        .temaliListe(tema)
        .navigationTitle("Ayarlar")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Bütün sayaçları sıfırla", isPresented: $sifirlaSorusu) {
            Button("Vazgeç", role: .cancel) {}
            Button("Sıfırla", role: .destructive) {
                depo.tumSayaclariSifirla()
                Haptik.paylasilan.sifirlandi()
            }
        } message: {
            Text("Sayaçlar sıfırlanır, istatistikler korunur.")
        }
        .sheet(item: $paylasilanYedek) { dosya in
            PaylasimSayfasi(ogeler: [dosya.url])
        }
        .fileImporter(isPresented: $yedekSeciciAcik, allowedContentTypes: [.json]) { sonuc in
            yedekSecildi(sonuc)
        }
        .alert("Yedeği geri yükle", isPresented: geriYuklemeBaglantisi, presenting: bekleyenOzet) { _ in
            Button("Birleştir") { yedegiUygula(birlestir: true) }
            Button("Üzerine yaz", role: .destructive) { yedegiUygula(birlestir: false) }
            Button("Vazgeç", role: .cancel) { yedegiBirak() }
        } message: { ozet in
            Text(ozetMetni(ozet))
        }
        .alert("Olmadı", isPresented: hataBaglantisi) {
            Button("Tamam", role: .cancel) { yedekHatasi = nil }
        } message: {
            Text(yedekHatasi ?? "")
        }
        .alert("İstatistikleri sil", isPresented: $istatistikSilSorusu) {
            Button("Vazgeç", role: .cancel) {}
            Button("Sil", role: .destructive) {
                depo.istatistikleriSil()
                Haptik.paylasilan.sifirlandi()
            }
        } message: {
            Text("Bütün gün kayıtları, oturum geçmişi ve sayaçlar silinir. Bu işlem geri alınamaz.")
        }
    }

    // MARK: - Sayma

    private var saymaBolumu: some View {
        Section {
            Picker("Sayma yöntemi", selection: $depo.ayarlar.saymaModu) {
                ForEach(SaymaModu.allCases) { mod in
                    Label(mod.baslik, systemImage: mod.simge).tag(mod)
                }
            }

            Text(depo.ayarlar.saymaModu.aciklama)
                .font(.caption)
                .foregroundStyle(tema.ikincilMetin)

            if depo.ayarlar.saymaModu == .surukleme {
                Toggle("Yönleri ters çevir", isOn: $depo.ayarlar.suruklemeTersCevir)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Kaydırma hassasiyeti")
                        Spacer()
                        Text("\(Int(depo.ayarlar.suruklemeEsigi)) pt")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    Slider(value: $depo.ayarlar.suruklemeEsigi, in: 12...70, step: 2) {
                        Text("Hassasiyet")
                    } minimumValueLabel: {
                        Image(systemName: "hare").font(.caption2)
                    } maximumValueLabel: {
                        Image(systemName: "tortoise").font(.caption2)
                    }
                    Text(depo.ayarlar.suruklemeCoklu
                         ? "Parmağını kaldırmadan kaydırdıkça her \(Int(depo.ayarlar.suruklemeEsigi)) puntoda bir sayar."
                         : "Kaydırmanın sayması için gereken en az mesafe: \(Int(depo.ayarlar.suruklemeEsigi)) punto.")
                        .font(.caption2)
                        .foregroundStyle(tema.ikincilMetin)
                }

                Toggle(isOn: $depo.ayarlar.suruklemeCoklu) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tek hamlede çoklu sayım")
                        Text("Kapalıyken her dokunuş+kaydırma yalnızca bir sayar. Açıkken parmağını kaldırmadan tespih çevirir gibi sayabilirsin.")
                            .font(.caption)
                            .foregroundStyle(tema.ikincilMetin)
                    }
                }
            }
        } header: {
            Text("Zikir Çekme")
        }
    }

    // MARK: - Ses

    private var sesBolumu: some View {
        Section {
            Toggle("Sesli tespih", isOn: $depo.ayarlar.sesAcik)
                .onChange(of: depo.ayarlar.sesAcik) { _, acik in
                    if acik {
                        StokSesCalar.gerekirseHazirla(depo.ayarlar, zorla: true)
                        sesOnizlemesiTetikle(zorla: true)
                    }
                }

            if depo.ayarlar.sesAcik {
                // Hazır kayıtlar önce; sentez motoru en sonda ayrı bir seçenek
                // olarak durur ve ayarları ancak o seçilince açılır.
                // Gerçek kayıtlar önce — sentezler ve "kendi sesini kur"
                // altlarında ayrı bölümlerde durur.
                Picker("Ses", selection: $depo.ayarlar.vurusSesi) {
                    Section("Kayıtlar") {
                        ForEach(VurusSesi.kayitlar) { ses in
                            Text(ses.baslik).tag(ses)
                        }
                    }
                    Section("Sentez") {
                        ForEach(VurusSesi.sentezler) { ses in
                            Text(ses.baslik).tag(ses)
                        }
                        Text(VurusSesi.motor.baslik).tag(VurusSesi.motor)
                    }
                }
                .onChange(of: depo.ayarlar.vurusSesi) { _, _ in
                    StokSesCalar.gerekirseHazirla(depo.ayarlar, zorla: true)
                    sesOnizlemesiTetikle(zorla: true)
                }

                Text(depo.ayarlar.vurusSesi.aciklama)
                    .font(.caption)
                    .foregroundStyle(tema.ikincilMetin)

                Button {
                    StokSesCalar.onizle(depo.ayarlar)
                } label: {
                    Label("Dinle", systemImage: "play.circle")
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Ses seviyesi")
                        Spacer()
                        Text("%\(Int(depo.ayarlar.sesSeviyesi * 100))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    Slider(value: $depo.ayarlar.sesSeviyesi, in: 0...1) { editing in
                        if !editing { sesOnizlemesiTetikle(zorla: true) }
                    }
                }
            }

            if depo.ayarlar.sesAcik, depo.ayarlar.vurusSesi == .motor {
                XYPed(
                    x: $depo.ayarlar.sesPerde,
                    y: $depo.ayarlar.sesTokluk,
                    xEtiketleri: ("pes", "tiz"),
                    yEtiketleri: ("kuru / tık", "dolgun / çınlayan"),
                    degisti: { sesOnizlemesiTetikle() }
                )
                .padding(.vertical, 4)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Uzunluk")
                        Spacer()
                        Text("%\(Int(depo.ayarlar.sesUzunluk * 100))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    Slider(value: $depo.ayarlar.sesUzunluk, in: 0...1) { editing in
                        if !editing { sesOnizlemesiTetikle(zorla: true) }
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Ton")
                        Spacer()
                        Text("%\(Int(depo.ayarlar.sesTon * 100))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    Slider(value: $depo.ayarlar.sesTon, in: 0...1) { editing in
                        if !editing { sesOnizlemesiTetikle(zorla: true) }
                    }
                    Text("Düşükte sıcak/ahşap, yüksekte parlak/metalik bir karaktere kayar.")
                        .font(.caption2)
                        .foregroundStyle(tema.ucuncuMetin)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Doku")
                        Spacer()
                        Text("%\(Int(depo.ayarlar.sesDoku * 100))")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    Slider(value: $depo.ayarlar.sesDoku, in: 0...1) { editing in
                        if !editing { sesOnizlemesiTetikle(zorla: true) }
                    }
                    Text("Sıfırda tek nota. Arttıkça sesin içinde birbirine yakın birkaç kip birden titreşir; tane tek perdeli olmaktan çıkar, dolgunlaşır ve genişler.")
                        .font(.caption2)
                        .foregroundStyle(tema.ucuncuMetin)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Hazır sesler")
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(SesOnAyari.hepsi) { onAyar in
                                Button {
                                    depo.ayarlar.sesPerde = onAyar.perde
                                    depo.ayarlar.sesTokluk = onAyar.tokluk
                                    depo.ayarlar.sesTon = onAyar.ton
                                    depo.ayarlar.sesDoku = onAyar.doku
                                    depo.ayarlar.sesUzunluk = onAyar.uzunluk
                                    sesOnizlemesiTetikle(zorla: true)
                                    Haptik.paylasilan.secim()
                                } label: {
                                    VStack(spacing: 6) {
                                        Image(systemName: onAyar.simge)
                                            .font(.title3)
                                            .foregroundStyle(tema.vurgu)
                                            .frame(width: 44, height: 44)
                                            .background(tema.dolgu, in: Circle())
                                        Text(onAyar.isim)
                                            .font(.caption2)
                                            .foregroundStyle(tema.ikincilMetin)
                                            .lineLimit(1)
                                            .frame(width: 64)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Button {
                    sesOnizlemesiTetikle(zorla: true)
                } label: {
                    Label("Sesi dene", systemImage: "speaker.wave.2")
                }
            }
        } header: {
            Text("Ses")
        } footer: {
            Text("Titreşimden bağımsızdır; ikisi birlikte açık kalabilir. Sessiz moddayken (kenar anahtarı) bu ses de kısılır.")
        }
    }

    /// Pad sürüklenirken veya kaydırıcı bırakıldığında anlık önizleme çalar.
    /// `zorla` verilmezse art arda gelen çağrılar kısılır (aksi hâlde pad
    /// sürüklenirken saniyede onlarca ses üst üste biner).
    private func sesOnizlemesiTetikle(zorla: Bool = false) {
        let simdi = Date()
        guard zorla || simdi.timeIntervalSince(sonSesOnizleme) > 0.13 else { return }
        sonSesOnizleme = simdi
        StokSesCalar.onizle(depo.ayarlar)
    }

    // MARK: - Titreşim

    private var titresimBolumu: some View {
        Section {
            Picker("Her vuruşta", selection: $depo.ayarlar.vurusTitresimi) {
                ForEach(TitresimSiddeti.allCases) { siddet in
                    Text(siddet.baslik).tag(siddet)
                }
            }
            .onChange(of: depo.ayarlar.vurusTitresimi) { _, yeni in
                Haptik.paylasilan.onizle(yeni)
            }

            Text(depo.ayarlar.vurusTitresimi.aciklama)
                .font(.caption)
                .foregroundStyle(tema.ikincilMetin)

            Picker("Doruk deseni", selection: $depo.ayarlar.dorukDeseni) {
                ForEach(DorukDeseni.allCases) { desen in
                    Text(desen.baslik).tag(desen)
                }
            }
            .onChange(of: depo.ayarlar.dorukDeseni) { _, yeni in
                Haptik.paylasilan.hazirla()
                Haptik.paylasilan.doruk(yeni)
            }

            Text(depo.ayarlar.dorukDeseni.aciklama)
                .font(.caption)
                .foregroundStyle(tema.ikincilMetin)

            Picker("Doruk aralığı", selection: $depo.ayarlar.dorukAraligi) {
                Text("Kapalı").tag(0)
                Text("10'da bir").tag(10)
                Text("33'te bir").tag(33)
                Text("50'de bir").tag(50)
                Text("99'da bir").tag(99)
                Text("100'de bir").tag(100)
            }

            Toggle("Hedefte özel titreşim", isOn: $depo.ayarlar.hedefteTitresim)
            Toggle("Geri sayarken titreşim", isOn: $depo.ayarlar.geriSayimTitresimi)

            Toggle(isOn: $depo.ayarlar.zenDalgaTitresimi) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Zen'de dalga titreşimi")
                    Text("Dalgalar yayılırken hafif, sürekli bir titreşim; halka kenara her çarptığında kabarır ve dalgayla birlikte söner.")
                        .font(.caption)
                        .foregroundStyle(tema.ikincilMetin)
                }
            }

            Toggle(isOn: $depo.ayarlar.carkSerbestDonus) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Çark serbest dönsün")
                    Text("Açıkken çark savurunca dönmeye devam eder ve geçen her diş bir zikir sayar — serbest dönen fare tekerleği gibi. Kapalıyken yalnızca parmak hareket ettiği sürece sayar.")
                        .font(.caption)
                        .foregroundStyle(tema.ikincilMetin)
                }
            }

            Button {
                Haptik.paylasilan.onizle(depo.ayarlar.vurusTitresimi)
            } label: {
                Label("Vuruş titreşimini dene", systemImage: "hand.tap")
            }

            Button {
                Haptik.paylasilan.hazirla()
                Haptik.paylasilan.hedefTamamlandi()
            } label: {
                Label("Hedef titreşimini dene", systemImage: "waveform")
            }

            HStack(spacing: 8) {
                Image(systemName: haptik.durum.simge)
                    .foregroundStyle(haptik.durum == .coreHaptics ? Color.green : Color.orange)
                VStack(alignment: .leading, spacing: 2) {
                    Text(haptik.durum.metin)
                        .font(.caption)
                    if let hata = haptik.sonHata {
                        Text(hata)
                            .font(.caption2)
                            .foregroundStyle(tema.ucuncuMetin)
                    }
                }
            }
        } header: {
            Text("Titreşim")
        } footer: {
            Text("Şiddet arttıkça vuruş sertleşmez, ağırlaşır: yoğunluk yükselirken keskinlik düşürülür ve üst iki kademeye kısa bir gövde eklenir. Titreşim hiç gelmiyorsa cihazın Ayarlar → Sesler ve Dokunsal Tepkiler bölümünde sistem titreşiminin açık olduğunu kontrol et; simülatörde haptik yoktur.")
        }
    }

    // MARK: - Görünüm

    private var gorunumBolumu: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Tema")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Tema.allCases) { t in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    depo.ayarlar.tema = t
                                }
                                Haptik.paylasilan.secim()
                            } label: {
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(t.onizlemeGradyani)
                                        .frame(width: 38, height: 38)
                                        .overlay {
                                            if depo.ayarlar.tema == t {
                                                Image(systemName: "checkmark")
                                                    .font(.caption.weight(.bold))
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                        .overlay {
                                            Circle()
                                                .stroke(depo.ayarlar.tema == t ? t.vurgu : .clear, lineWidth: 3)
                                                .frame(width: 44, height: 44)
                                        }
                                    Text(t.baslik)
                                        .font(.caption2)
                                        .foregroundStyle(depo.ayarlar.tema == t ? .primary : .secondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Toggle("Sayaçta Arapça metni göster", isOn: $depo.ayarlar.arapcaGoster)
            Toggle("Sayaçta anlamı göster", isOn: $depo.ayarlar.anlamGoster)
            Toggle("Listelerde ebced değerini göster", isOn: $depo.ayarlar.ebcedGoster)
            Toggle("Çekilen yerine kalanı göster", isOn: $depo.ayarlar.kalaniGoster)
            Toggle("Hedefte sayacı sıfırla", isOn: $depo.ayarlar.hedefteOtomatikSifirla)
            Toggle("Zikir çekerken ekran kapanmasın", isOn: $depo.ayarlar.ekranAcikKalsin)
        } header: {
            Text("Görünüm")
        } footer: {
            Text(depo.ayarlar.tema.aciklama)
        }
    }

    // MARK: - Hatırlatmalar

    private var hatirlatmaBolumu: some View {
        Section {
            NavigationLink {
                HatirlaticilarGorunum()
            } label: {
                HStack {
                    Label("Hatırlatmalar", systemImage: "bell")
                    Spacer()
                    if !depo.hatirlaticilar.isEmpty {
                        Text("\(depo.hatirlaticilar.filter(\.acik).count)")
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                }
            }
        } footer: {
            Text("Kendi seçtiğin saatlerde vird ya da zikir hatırlatması. Uygulamanın istediği tek izin budur; kurmazsan hiç sorulmaz.")
        }
    }

    // MARK: - Veri

    private var veriBolumu: some View {
        Section {
            Button {
                if let url = depo.yedekDosyasiOlustur() {
                    paylasilanYedek = PaylasilanDosya(url: url)
                    Haptik.paylasilan.secim()
                } else {
                    yedekHatasi = "Yedek dosyası oluşturulamadı."
                }
            } label: {
                Label("Yedeği dışa aktar", systemImage: "square.and.arrow.up")
            }

            Button {
                yedekSeciciAcik = true
            } label: {
                Label("Yedekten geri yükle", systemImage: "square.and.arrow.down")
            }

            Button {
                sifirlaSorusu = true
            } label: {
                Label("Bütün sayaçları sıfırla", systemImage: "arrow.counterclockwise")
            }

            Button {
                depo.virdiVarsayilanaDondur()
                Haptik.paylasilan.secim()
            } label: {
                Label("Gün virdlerini varsayılana döndür", systemImage: "calendar.badge.exclamationmark")
            }

            Button(role: .destructive) {
                istatistikSilSorusu = true
            } label: {
                Label("İstatistikleri sil", systemImage: "trash")
            }
        } header: {
            Text("Veri")
        } footer: {
            Text("Yedek; sayaçları, bütün gün kayıtlarını, oturum geçmişini, kendi zikirlerini ve ayarları içeren tek bir dosyadır. Dosyalar'a, iCloud Drive'a ya da başka bir cihaza gönderebilirsin. Uygulama silinirse veriler de silinir; ara ara yedek almakta fayda var.")
        }
    }

    // MARK: - Yedekleme yardımcıları

    private var geriYuklemeBaglantisi: Binding<Bool> {
        Binding(
            get: { bekleyenOzet != nil },
            set: { if !$0 { yedegiBirak() } }
        )
    }

    private var hataBaglantisi: Binding<Bool> {
        Binding(
            get: { yedekHatasi != nil },
            set: { if !$0 { yedekHatasi = nil } }
        )
    }

    private func yedekSecildi(_ sonuc: Result<URL, Error>) {
        switch sonuc {
        case .success(let url):
            // Dosya uygulamanın kum havuzunun dışından geliyor; okumadan önce
            // erişim açılmalı, okuduktan sonra kapatılmalı.
            let erisim = url.startAccessingSecurityScopedResource()
            defer { if erisim { url.stopAccessingSecurityScopedResource() } }

            guard let veri = try? Data(contentsOf: url) else {
                yedekHatasi = "Dosya okunamadı."
                return
            }
            guard let ozet = depo.yedekOzeti(veri) else {
                yedekHatasi = "Bu dosya Zikir yedeği gibi görünmüyor."
                return
            }
            bekleyenYedek = veri
            bekleyenOzet = ozet

        case .failure(let hata):
            yedekHatasi = hata.localizedDescription
        }
    }

    private func yedegiUygula(birlestir: Bool) {
        guard let veri = bekleyenYedek else { return }
        let oldu = depo.yedegiUygula(veri, birlestir: birlestir)
        yedegiBirak()
        if oldu {
            Haptik.paylasilan.hedefTamamlandi()
        } else {
            yedekHatasi = "Yedek uygulanamadı."
        }
    }

    private func yedegiBirak() {
        bekleyenYedek = nil
        bekleyenOzet = nil
    }

    private func ozetMetni(_ ozet: ZikirDepo.YedekOzeti) -> String {
        var satirlar: [String] = []
        if let tarih = ozet.tarih {
            satirlar.append("Yedek tarihi: " + tarih.formatted(date: .abbreviated, time: .shortened))
        }
        satirlar.append("\(ozet.gunSayisi) gün kaydı · \(ozet.oturumSayisi) oturum")
        satirlar.append("Toplam \(ozet.toplamCekilen) zikir")
        if ozet.kendiZikirSayisi > 0 {
            satirlar.append("\(ozet.kendiZikirSayisi) kendi zikrin")
        }
        satirlar.append("")
        satirlar.append("Birleştir: bu cihazdaki hiçbir şey silinmez, yedekteki eksikler eklenir.")
        satirlar.append("Üzerine yaz: bu cihazdaki veriler silinir, yedek aynen kurulur.")
        return satirlar.joined(separator: "\n")
    }

    // MARK: - Hakkında

    private var hakkindaBolumu: some View {
        Section {
            NavigationLink {
                HakkindaGorunum()
            } label: {
                Label("Tesbih hakkında", systemImage: "info.circle")
            }

            LabeledContent("Zikir sayısı", value: "\(depo.tumZikirler.count)")
            LabeledContent("Esmâü'l-Hüsnâ", value: "\(EsmaulHusna.hepsi.count)")
            LabeledContent("Kendi zikirlerin", value: "\(depo.zikirler(kategori: .kendi).count)")
        } header: {
            Text("Hakkında")
        } footer: {
            Text("""
            Kur'ân âyetlerinin Arapça metni Uthmânî imlâdır. Hadis referansları ilgili zikrin \
            detay sayfasında belirtilmiştir. Günlere göre esmâ tertibi tasavvuf geleneğinde \
            nakledilen bir uygulamadır; kaynak birliği yoktur ve düzenlenebilir. Ebced, \
            Meşrikî tertibe göre hesaplanır.
            """)
        }
    }
}

#Preview {
    NavigationStack { AyarlarGorunum() }
        .environmentObject(ZikirDepo(diskeYaz: false))
}
