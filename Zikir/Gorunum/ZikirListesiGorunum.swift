import SwiftUI

// MARK: - Zikir listesi

struct ZikirListesiGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @EnvironmentObject private var yonlendirme: Yonlendirme

    @State private var arama = ""
    @State private var kategori: ZikirKategori? = nil
    @State private var yeniZikirAcik = false

    private var gosterilecekler: [Zikir] {
        let temel = arama.isEmpty ? depo.tumZikirler : depo.ara(arama)
        guard let kategori else { return temel }
        return temel.filter { $0.kategori == kategori }
    }

    private var favoriler: [Zikir] {
        arama.isEmpty && kategori == nil ? depo.favoriZikirler : []
    }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    if !favoriler.isEmpty {
                        Section("Favoriler") {
                            ForEach(favoriler) { zikir in satir(zikir) }
                        }
                    }

                    ForEach(ZikirKategori.allCases) { kat in
                        let liste = gosterilecekler.filter { $0.kategori == kat }
                        if !liste.isEmpty {
                            Section {
                                ForEach(liste) { zikir in satir(zikir) }
                                    .onDelete { indeksler in sil(kat: kat, liste: liste, indeksler: indeksler) }
                            } header: {
                                Text(kat.baslik)
                            } footer: {
                                if kat == .esma {
                                    Text("Devir sayıları, her ismin harf-i tarifsiz ebced-i kebîr değeridir. Sayaç ekranından 33 / 100 / serbest devre geçebilirsin.")
                                } else if kat == .kendi, liste.isEmpty == false {
                                    Text("Kendi eklediğin zikirleri sola kaydırarak silebilirsin.")
                                }
                            }
                        }
                    }

                    if gosterilecekler.isEmpty {
                        ContentUnavailableView(
                            "Sonuç yok",
                            systemImage: "magnifyingglass",
                            description: Text("Okunuş, anlam, Arapça yazım veya ebced değeriyle arayabilirsin.")
                        )
                    }
            
                }
                .temaliSatir(tema)
            }
            .listStyle(.insetGrouped)
            .temaliListe(tema)
            .navigationTitle("Zikirler")
            .searchable(text: $arama, prompt: "Zikir, anlam veya ebced ara")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { kategoriMenusu }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        EbcedGorunum(kokEkran: false)
                    } label: {
                        Image(systemName: "number.square")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { yeniZikirAcik = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $yeniZikirAcik) { YeniZikirGorunum() }
        }
    }

    private var kategoriMenusu: some View {
        Menu {
            Button { kategori = nil } label: {
                if kategori == nil {
                    Label("Tümü", systemImage: "checkmark")
                } else {
                    Text("Tümü")
                }
            }
            ForEach(ZikirKategori.allCases) { kat in
                Button { kategori = kat } label: {
                    Label(kat.baslik, systemImage: kategori == kat ? "checkmark" : kat.simge)
                }
            }
        } label: {
            Image(systemName: kategori == nil ? "line.3.horizontal.decrease.circle" : "line.3.horizontal.decrease.circle.fill")
        }
    }

    private func satir(_ zikir: Zikir) -> some View {
        NavigationLink {
            ZikirDetayGorunum(zikirID: zikir.id)
        } label: {
            ZikirSatiri(
                zikir: zikir,
                sayac: depo.sayac(zikir.id),
                ebcedGoster: depo.ayarlar.ebcedGoster,
                favoriMi: depo.favoriler.contains(zikir.id)
            )
        }
        .swipeActions(edge: .leading) {
            Button {
                depo.seciliZikirID = zikir.id
                yonlendirme.sekme = .sayac
                Haptik.paylasilan.secim()
            } label: {
                Label("Çek", systemImage: "play.fill")
            }
            .tint(.accentColor)
        }
        .contextMenu {
            Button {
                depo.seciliZikirID = zikir.id
                yonlendirme.sekme = .sayac
            } label: { Label("Tesbihte aç", systemImage: "circle.circle") }

            Button {
                depo.favoriDegistir(zikir)
            } label: {
                Label(
                    depo.favoriler.contains(zikir.id) ? "Favoriden çıkar" : "Favorilere ekle",
                    systemImage: depo.favoriler.contains(zikir.id) ? "star.slash" : "star"
                )
            }
        }
    }

    private func sil(kat: ZikirKategori, liste: [Zikir], indeksler: IndexSet) {
        guard kat == .kendi else { return }
        for indeks in indeksler { depo.sil(liste[indeks]) }
    }
}

// MARK: - Zikir seçici (sayaç ekranındaki sayfa)

struct ZikirSeciciGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @Environment(\.dismiss) private var kapat

    let secildi: (Zikir) -> Void

    @State private var arama = ""

    private var liste: [Zikir] { arama.isEmpty ? depo.tumZikirler : depo.ara(arama) }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    if arama.isEmpty, !depo.favoriZikirler.isEmpty {
                        Section("Favoriler") {
                            ForEach(depo.favoriZikirler) { zikir in dugme(zikir) }
                        }
                    }
                    ForEach(ZikirKategori.allCases) { kat in
                        let alt = liste.filter { $0.kategori == kat }
                        if !alt.isEmpty {
                            Section(kat.baslik) {
                                ForEach(alt) { zikir in dugme(zikir) }
                            }
                        }
                    }
            
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Zikir seç")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $arama, prompt: "Ara")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { kapat() }
                }
            }
        }
    }

    private func dugme(_ zikir: Zikir) -> some View {
        Button {
            secildi(zikir)
            kapat()
        } label: {
            HStack {
                ZikirSatiri(zikir: zikir, ebcedGoster: depo.ayarlar.ebcedGoster,
                            favoriMi: depo.favoriler.contains(zikir.id))
                if zikir.id == depo.seciliZikirID {
                    Image(systemName: "checkmark")
                        .foregroundStyle(tema.vurgu)
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Detay

struct ZikirDetayGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @EnvironmentObject private var yonlendirme: Yonlendirme

    let zikirID: String
    @State private var duzenleAcik = false

    private var zikir: Zikir? { depo.zikir(zikirID) }

    var body: some View {
        if let zikir {
            List {
                Group {
                    Section {
                        VStack(spacing: 14) {
                            ArapcaMetin(metin: zikir.arapca, boyut: zikir.arapca.count > 60 ? 22 : 32)
                                .frame(maxWidth: .infinity)
                            Text(zikir.okunus)
                                .font(.headline)
                                .multilineTextAlignment(.center)
                            if !zikir.anlam.isEmpty {
                                Text(zikir.anlam)
                                    .font(.subheadline)
                                    .foregroundStyle(tema.ikincilMetin)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                    }

                    if !zikir.okunusTam.isEmpty {
                        Section("Okunuş") {
                            Text(zikir.okunusTam)
                                .font(.callout)
                                .foregroundStyle(tema.metin)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    if !zikir.meal.isEmpty {
                        Section("Meal") {
                            Text(zikir.meal)
                                .font(.callout)
                                .foregroundStyle(tema.metin)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    Section("Ebced") {
                        LabeledContent("Ebced-i kebîr", value: "\(zikir.ebced)")
                        LabeledContent("Ebced-i sagîr", value: "\(zikir.ebcedSagir)")
                        if Ebced.harfiTarifVar(zikir.arapca) {
                            LabeledContent("Harf-i tarif ile", value: "\(Ebced.kebir(zikir.arapca))")
                        }
                        NavigationLink {
                            EbcedGorunum(baslangicMetni: zikir.arapca, kokEkran: false)
                        } label: {
                            Label("Harf dökümünü gör", systemImage: "number.square")
                        }
                    }

                    Section("Zikir") {
                        LabeledContent("Devir", value: zikir.hedef > 0 ? "\(zikir.hedef)" : "Serbest")
                        LabeledContent("Sayaç", value: "\(depo.sayac(zikir.id))")
                        LabeledContent("Bugün", value: "\(depo.bugunToplami(zikir.id))")
                        if !zikir.etiket.isEmpty {
                            LabeledContent("Etiket", value: zikir.etiket)
                        }
                        if !zikir.kaynak.isEmpty {
                            LabeledContent("Kaynak", value: zikir.kaynak)
                        }
                    }

                    if let sira = zikir.esmaSirasi {
                        kuranBolumu(sira)
                        gunBolumu(zikir.id)
                    }

                    Section {
                        Button {
                            depo.seciliZikirID = zikir.id
                            yonlendirme.sekme = .sayac
                            Haptik.paylasilan.secim()
                        } label: {
                            Label("Tesbihte aç", systemImage: "circle.circle")
                        }

                        Button {
                            depo.favoriDegistir(zikir)
                        } label: {
                            Label(
                                depo.favoriler.contains(zikir.id) ? "Favoriden çıkar" : "Favorilere ekle",
                                systemImage: depo.favoriler.contains(zikir.id) ? "star.slash" : "star"
                            )
                        }

                        Button { duzenleAcik = true } label: {
                            Label("Düzenle", systemImage: "pencil")
                        }

                        if !zikir.kullaniciZikri, depo.ozelDuzenlemeler[zikir.id] != nil {
                            Button {
                                depo.zikirDuzenlemesiniSil(zikir)
                            } label: {
                                Label("Aslına dön", systemImage: "arrow.uturn.backward")
                            }
                        }
                    }
            
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle(zikir.okunus)
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $duzenleAcik) {
                YeniZikirGorunum(duzenlenen: zikir)
            }
        } else {
            ContentUnavailableView("Zikir bulunamadı", systemImage: "questionmark.circle")
        }
    }

    // MARK: - Esmâya özel bölümler

    /// İsmin Kur'ân'daki geçişi. Sayı da âyetler de elle yazılmadı:
    /// `Veri/EsmaBilgi.swift` Kur'ân metninde arama yapılarak üretildi.
    @ViewBuilder
    private func kuranBolumu(_ sira: Int) -> some View {
        let sayi = EsmaBilgi.sayi(sira: sira)
        let ayetler = EsmaBilgi.ayet(sira: sira)

        Section {
            if sayi == 0 {
                Text("Bu isim Kur'ân'da bu kalıpla geçmez. Tirmizî'nin naklettiği doksan dokuzluk listeden gelir; mânası Kur'ân'da çoğu zaman fiil olarak bulunur.")
                    .font(.footnote)
                    .foregroundStyle(tema.ikincilMetin)
            } else {
                LabeledContent("Geçtiği âyet", value: "\(sayi)")
                ForEach(ayetler) { ayet in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(ayet.numara)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(tema.vurgu)
                        Text(ayet.meal)
                            .font(.footnote)
                            .foregroundStyle(tema.metin)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, 3)
                }
            }
        } header: {
            Text("Kur'ân'da")
        } footer: {
            if sayi > 0 {
                Text("Sayı, **kelimenin** geçtiği âyet sayısıdır; hepsi ilâhî isim olarak kullanılmış demek değildir. Örnek âyetler, ismin lafza-i celâlle birlikte ve marife geçtiği yerlerden seçilmiştir. Meal: Diyanet.")
            }
        }
    }

    /// Bu isim haftanın hangi gününün virdinde? Tablo düzenlenebilir olduğu
    /// için sabit değil, o anki listeden okunur.
    @ViewBuilder
    private func gunBolumu(_ zikirID: String) -> some View {
        let gunler = depo.gunVirdleri.filter { $0.zikirIDleri.contains(zikirID) }
        if !gunler.isEmpty {
            Section("Gün") {
                ForEach(gunler) { gun in
                    LabeledContent("Vird", value: gun.gunAdi)
                }
            }
        }
    }
}
