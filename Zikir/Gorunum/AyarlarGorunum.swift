import SwiftUI

struct AyarlarGorunum: View {
    @EnvironmentObject private var depo: ZikirDepo
    @State private var sifirlaSorusu = false
    @State private var istatistikSilSorusu = false

    var body: some View {
        Form {
            saymaBolumu
            titresimBolumu
            gorunumBolumu
            veriBolumu
            hakkindaBolumu
        }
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
                .foregroundStyle(.secondary)

            if depo.ayarlar.saymaModu == .surukleme {
                Toggle("Yönleri ters çevir", isOn: $depo.ayarlar.suruklemeTersCevir)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Kaydırma hassasiyeti")
                        Spacer()
                        Text("\(Int(depo.ayarlar.suruklemeEsigi)) pt")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $depo.ayarlar.suruklemeEsigi, in: 12...70, step: 2) {
                        Text("Hassasiyet")
                    } minimumValueLabel: {
                        Image(systemName: "hare").font(.caption2)
                    } maximumValueLabel: {
                        Image(systemName: "tortoise").font(.caption2)
                    }
                    Text("Parmağını kaydırırken her \(Int(depo.ayarlar.suruklemeEsigi)) punto bir zikir sayar; tek hamlede birden çok sayabilirsin.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        } header: {
            Text("Zikir Çekme")
        }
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
                Haptik.paylasilan.vurus(yeni)
            }

            Picker("Doruk deseni", selection: $depo.ayarlar.dorukDeseni) {
                ForEach(DorukDeseni.allCases) { desen in
                    Text(desen.baslik).tag(desen)
                }
            }
            .onChange(of: depo.ayarlar.dorukDeseni) { _, yeni in
                Haptik.paylasilan.doruk(yeni)
            }

            Text(depo.ayarlar.dorukDeseni.aciklama)
                .font(.caption)
                .foregroundStyle(.secondary)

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

            Button {
                Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
            } label: {
                Label("Vuruş titreşimini dene", systemImage: "hand.tap")
            }

            Button {
                Haptik.paylasilan.hedefTamamlandi()
            } label: {
                Label("Hedef titreşimini dene", systemImage: "waveform")
            }
        } header: {
            Text("Titreşim")
        } footer: {
            Text("Titreşimler CoreHaptics ile üretilir; desteklemeyen cihazlarda standart iOS geri bildirimlerine düşülür. Cihazın Ayarlar → Sesler ve Dokunsal Tepkiler bölümünde sistem titreşimi kapalıysa hiçbiri çalışmaz.")
        }
    }

    // MARK: - Görünüm

    private var gorunumBolumu: some View {
        Section {
            VStack(alignment: .leading, spacing: 8) {
                Text("Tema")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(UygulamaTemas.allCases) { t in
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    depo.ayarlar.tema = t
                                }
                                Haptik.paylasilan.secim()
                            } label: {
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(t.onizleme)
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
                                                .stroke(depo.ayarlar.tema == t ? t.accent : .clear, lineWidth: 3)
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
            Text("Uygulama iOS’un açık/koyu tema ayarını takip eder; renk teması bağımsız olarak seçilir.")
        }
    }

    // MARK: - Veri

    private var veriBolumu: some View {
        Section("Veri") {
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
        }
    }

    // MARK: - Hakkında

    private var hakkindaBolumu: some View {
        Section {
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
