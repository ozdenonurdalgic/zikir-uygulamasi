import SwiftUI

/// Düzenli çekilmek istenen zikirlerin klasörler hâlinde tutulduğu ekran.
///
/// Hedefler ayrı bir sayaç tutmaz: ilerleme, uygulamanın zaten kaydettiği
/// günlük toplamlardan hesaplanır. Zikri nereden çekersen çek — sayaç, vird,
/// zen ya da otomatik — hedefe işler.
struct HedeflerGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @EnvironmentObject private var yonlendirme: Yonlendirme

    @State private var hedefEkleAcik = false
    @State private var yeniZikirAcik = false
    @State private var klasorSorusu = false
    @State private var yeniKlasorAdi = ""
    @State private var eklenecekKlasor: UUID?
    @State private var adiDegisenKlasor: UUID?

    var body: some View {
        NavigationStack {
            List {
                Group {
                    if depo.hedefKlasorleri.isEmpty {
                        bosDurum
                    }

                    ForEach(depo.hedefKlasorleri) { klasor in
                        klasorBolumu(klasor)
                    }
                }
                .temaliSatir(tema)
            }
            .listStyle(.insetGrouped)
            .temaliListe(tema)
            .navigationTitle("Hedeflerim")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            eklenecekKlasor = depo.hedefKlasorleri.first?.id
                            hedefEkleAcik = true
                        } label: {
                            Label("Hedef ekle", systemImage: "target")
                        }
                        .disabled(depo.hedefKlasorleri.isEmpty)

                        Button {
                            yeniKlasorAdi = ""
                            adiDegisenKlasor = nil
                            klasorSorusu = true
                        } label: {
                            Label("Klasör ekle", systemImage: "folder.badge.plus")
                        }

                        Divider()

                        Button {
                            yeniZikirAcik = true
                        } label: {
                            Label("Yeni zikir yaz", systemImage: "square.and.pencil")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $hedefEkleAcik) {
                HedefEkleGorunum(baslangicKlasoru: eklenecekKlasor)
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
            }
            .sheet(isPresented: $yeniZikirAcik) {
                YeniZikirGorunum()
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
            }
            .alert(adiDegisenKlasor == nil ? "Yeni klasör" : "Klasörü yeniden adlandır",
                   isPresented: $klasorSorusu) {
                TextField("Klasör adı", text: $yeniKlasorAdi)
                Button("Kaydet") {
                    if let id = adiDegisenKlasor {
                        depo.klasorAdiDegistir(id, ad: yeniKlasorAdi)
                    } else {
                        depo.klasorEkle(yeniKlasorAdi)
                    }
                    yeniKlasorAdi = ""
                    adiDegisenKlasor = nil
                    Haptik.paylasilan.secim()
                }
                Button("Vazgeç", role: .cancel) {
                    yeniKlasorAdi = ""
                    adiDegisenKlasor = nil
                }
            } message: {
                Text("Klasör, birlikte takip etmek istediğin hedefleri bir arada tutar: \"Sabah\", \"Şifa niyetine\", \"Ramazan\" gibi.")
            }
        }
    }

    // MARK: - Bölümler

    private var bosDurum: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Text("Henüz hedef yok")
                    .font(.headline)
                    .foregroundStyle(tema.metin)
                Text("""
                Düzenli çekmek istediğin zikirleri buraya koy: günde 100 istiğfar, \
                haftada 500 salavât, yılda 12.000 tehlil gibi. İlerleme, uygulamanın \
                zaten tuttuğu sayılardan hesaplanır — zikri nereden çekersen çek buraya işler.
                """)
                .font(.footnote)
                .foregroundStyle(tema.ikincilMetin)
                .fixedSize(horizontal: false, vertical: true)

                Button {
                    yeniKlasorAdi = ""
                    adiDegisenKlasor = nil
                    klasorSorusu = true
                } label: {
                    Label("İlk klasörü oluştur", systemImage: "folder.badge.plus")
                        .font(.subheadline)
                }
                .buttonStyle(.bordered)
                .padding(.top, 2)
            }
            .padding(.vertical, 6)
        }
    }

    private func klasorBolumu(_ klasor: HedefKlasoru) -> some View {
        Section {
            if klasor.hedefler.isEmpty {
                Text("Bu klasörde henüz hedef yok.")
                    .font(.footnote)
                    .foregroundStyle(tema.ucuncuMetin)
            }

            ForEach(klasor.hedefler) { hedef in
                hedefSatiri(hedef)
            }
            .onDelete { indeksler in
                depo.hedefSil(klasorID: klasor.id, indeksler: indeksler)
            }

            Button {
                eklenecekKlasor = klasor.id
                hedefEkleAcik = true
            } label: {
                Label("Hedef ekle", systemImage: "plus")
                    .font(.footnote)
                    .foregroundStyle(tema.vurgu)
            }
        } header: {
            HStack {
                Text(klasor.ad)
                Spacer()
                Menu {
                    Button {
                        yeniKlasorAdi = klasor.ad
                        adiDegisenKlasor = klasor.id
                        klasorSorusu = true
                    } label: {
                        Label("Adını değiştir", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        depo.klasorSil(klasor.id)
                        Haptik.paylasilan.sifirlandi()
                    } label: {
                        Label("Klasörü sil", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(tema.ikincilMetin)
                }
            }
        }
    }

    private func hedefSatiri(_ hedef: Hedef) -> some View {
        let zikir = depo.zikir(hedef.zikirID)
        let toplam = depo.donemToplami(hedef.zikirID, hedef.duzen)
        let oran = hedef.adet > 0 ? min(1, Double(toplam) / Double(hedef.adet)) : 0
        let tamam = hedef.adet > 0 && toplam >= hedef.adet

        return Button {
            depo.acikOturumlariKapat()
            depo.seciliZikirID = hedef.zikirID
            yonlendirme.sekme = .sayac
            Haptik.paylasilan.secim()
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(zikir?.okunus ?? "Silinmiş zikir")
                        .font(.body.weight(.medium))
                        .foregroundStyle(tema.metin)
                        .lineLimit(1)

                    Spacer(minLength: 6)

                    Text("\(toplam) / \(hedef.adet)")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(tamam ? .green : tema.vurgu)
                }

                GeometryReader { olcu in
                    ZStack(alignment: .leading) {
                        Capsule().fill(tema.dolgu)
                        Capsule()
                            .fill(tamam ? Color.green : tema.vurgu)
                            .frame(width: olcu.size.width * oran)
                    }
                }
                .frame(height: 5)

                HStack(spacing: 6) {
                    Text(hedef.duzen.baslik)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(tema.ikincilMetin)
                    if tamam {
                        Label("tamam", systemImage: "checkmark.seal.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    } else if hedef.adet > toplam {
                        Text("· \(hedef.adet - toplam) kaldı")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(tema.ucuncuMetin)
                    }
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Hedef ekleme

/// Zikir seç, adet ve dönem ver, klasöre koy.
struct HedefEkleGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    var baslangicKlasoru: UUID?

    @State private var secilenZikir: Zikir?
    @State private var adet = 100
    @State private var duzen: HedefDuzeni = .gun
    @State private var klasorID: UUID?
    @State private var seciciAcik = false

    private static let hazirAdetler = [33, 100, 313, 500, 1000, 5000]

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section("Zikir") {
                        Button {
                            seciciAcik = true
                        } label: {
                            HStack {
                                Text(secilenZikir?.okunus ?? "Zikir seç")
                                    .foregroundStyle(secilenZikir == nil ? tema.ikincilMetin : tema.metin)
                                    .lineLimit(2)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(tema.ucuncuMetin)
                            }
                        }
                        .buttonStyle(.plain)
                    }

                    Section("Ne kadar") {
                        Picker("Dönem", selection: $duzen) {
                            ForEach(HedefDuzeni.allCases) { d in
                                Text(d.baslik).tag(d)
                            }
                        }
                        .pickerStyle(.segmented)

                        Stepper(value: $adet, in: 1...1_000_000, step: adetAdimi) {
                            HStack {
                                Text("Adet")
                                Spacer()
                                Text("\(adet)")
                                    .font(.body.monospacedDigit().weight(.medium))
                                    .foregroundStyle(tema.vurgu)
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Self.hazirAdetler, id: \.self) { sayi in
                                    Button {
                                        adet = sayi
                                        Haptik.paylasilan.secim()
                                    } label: {
                                        Text("\(sayi)")
                                            .font(.caption.monospacedDigit())
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(adet == sayi ? tema.vurgu.opacity(0.18) : tema.dolgu,
                                                        in: Capsule())
                                            .foregroundStyle(adet == sayi ? tema.vurgu : tema.ikincilMetin)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }

                    Section("Klasör") {
                        Picker("Klasör", selection: $klasorID) {
                            ForEach(depo.hedefKlasorleri) { klasor in
                                Text(klasor.ad).tag(Optional(klasor.id))
                            }
                        }
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Hedef ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Vazgeç") { kapat() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Ekle") { ekle() }
                        .disabled(secilenZikir == nil || klasorID == nil)
                }
            }
            .sheet(isPresented: $seciciAcik) {
                ZikirSeciciGorunum { secilen in
                    secilenZikir = secilen
                    if secilen.hedef > 0 { adet = secilen.hedef }
                }
                .environmentObject(depo)
                .environment(\.tema, depo.ayarlar.tema)
            }
            .onAppear {
                klasorID = baslangicKlasoru ?? depo.hedefKlasorleri.first?.id
            }
        }
    }

    /// Büyük sayılarda tek tek artırmak eziyet olur.
    private var adetAdimi: Int {
        switch adet {
        case ..<100:    return 1
        case ..<1000:   return 10
        case ..<10000:  return 100
        default:        return 1000
        }
    }

    private func ekle() {
        guard let zikir = secilenZikir, let klasorID else { return }
        depo.hedefEkle(Hedef(zikirID: zikir.id, adet: adet, duzen: duzen), klasorID: klasorID)
        Haptik.paylasilan.hedefTamamlandi()
        kapat()
    }
}

#Preview {
    HedeflerGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
        .environmentObject(Yonlendirme())
}
