import SwiftUI

struct EbcedGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo

    var baslangicMetni: String = ""
    /// Sekme kökü olarak mı açılıyor? Detay sayfasından itildiğinde `false`
    /// verilir ki ikinci bir NavigationStack (ve çift başlık çubuğu) oluşmasın.
    var kokEkran: Bool = true

    @State private var metin = ""
    @State private var harfiTarifsiz = true
    @State private var klavyeAcik = true
    @State private var yeniZikirAcik = false
    @FocusState private var alanOdakta: Bool

    private var kebir: Int { harfiTarifsiz ? Ebced.kokKebir(metin) : Ebced.kebir(metin) }
    private var sagir: Int {
        let kalan = kebir % 12
        return kalan == 0 ? 12 : kalan
    }
    private var dokum: [Ebced.HarfDegeri] { Ebced.dokum(metin, harfiTarifsiz: harfiTarifsiz) }

    /// Ebced değeri bu sayıya denk gelen esmâlar.
    private var esdegerEsmalar: [Zikir] {
        guard kebir > 0 else { return [] }
        return EsmaulHusna.hepsi.filter { $0.ebced == kebir && Ebced.normalize($0.arapca) != Ebced.normalize(metin) }
    }

    var body: some View {
        if kokEkran {
            NavigationStack { icerik }
        } else {
            icerik
        }
    }

    @ViewBuilder
    private var icerik: some View {
        Group {
            List {
                Group {
                    girisBolumu
                    if Ebced.gecerliMi(metin) {
                        sonucBolumu
                        dokumBolumu
                        if !esdegerEsmalar.isEmpty { esdegerBolumu }
                    }
                    tabloBolumu
                    aciklamaBolumu
            
                }
                .temaliSatir(tema)
            }
            .listStyle(.insetGrouped)
            .temaliListe(tema)
            .navigationTitle("Ebced Hesabı")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        klavyeAcik.toggle()
                        if klavyeAcik { alanOdakta = false }
                        Haptik.paylasilan.secim()
                    } label: {
                        Image(systemName: klavyeAcik ? "keyboard.chevron.compact.down" : "keyboard")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if klavyeAcik { arapcaKlavye }
            }
            .sheet(isPresented: $yeniZikirAcik) {
                YeniZikirGorunum(hazirArapca: metin, hazirHedef: kebir)
            }
            .onAppear { if metin.isEmpty { metin = baslangicMetni } }
        }
    }

    // MARK: - Bölümler

    private var girisBolumu: some View {
        Section {
            TextField("Arapça kelime veya isim", text: $metin)
                .font(.system(size: 30))
                .multilineTextAlignment(.center)
                .environment(\.layoutDirection, .rightToLeft)
                .focused($alanOdakta)
                .padding(.vertical, 6)

            Toggle(isOn: $harfiTarifsiz) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Harf-i tarifi (ال) sayma")
                    Text("Esmâ değerleri gelenekte tarifsiz köke göre verilir.")
                        .font(.caption)
                        .foregroundStyle(tema.ikincilMetin)
                }
            }
        } header: {
            Text("Kelime")
        } footer: {
            if !metin.isEmpty, !Ebced.gecerliMi(metin) {
                Text("Metinde ebcede giren Arapça harf bulunamadı.")
                    .foregroundStyle(.orange)
            }
        }
    }

    private var sonucBolumu: some View {
        Section("Sonuç") {
            VStack(spacing: 6) {
                Text("\(kebir)")
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(kebir)))
                    .animation(.snappy(duration: 0.2), value: kebir)
                Text("ebced-i kebîr")
                    .font(.caption)
                    .foregroundStyle(tema.ikincilMetin)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)

            LabeledContent("Ebced-i sagîr", value: "\(sagir)")
            if Ebced.harfiTarifVar(metin) {
                LabeledContent(
                    harfiTarifsiz ? "Harf-i tarif dâhil" : "Harf-i tarif hariç",
                    value: "\(harfiTarifsiz ? Ebced.kebir(metin) : Ebced.kokKebir(metin))"
                )
            }
            LabeledContent("Harf sayısı", value: "\(dokum.count)")

            Button {
                yeniZikirAcik = true
                Haptik.paylasilan.secim()
            } label: {
                Label("Bu sayıyı hedef alan zikir oluştur", systemImage: "plus.circle")
            }
        }
    }

    private var dokumBolumu: some View {
        Section("Harf dökümü") {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 8)], spacing: 8) {
                ForEach(dokum) { harf in
                    VStack(spacing: 2) {
                        Text(String(harf.harf))
                            .font(.system(size: 24))
                        Text("\(harf.deger)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(tema.dolgu, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                }
            }
            .padding(.vertical, 4)

            Text(dokum.map { "\($0.deger)" }.joined(separator: " + ") + " = \(kebir)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(tema.ikincilMetin)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var esdegerBolumu: some View {
        Section {
            ForEach(esdegerEsmalar) { esma in
                NavigationLink {
                    ZikirDetayGorunum(zikirID: esma.id)
                } label: {
                    ZikirSatiri(zikir: esma, ebcedGoster: true)
                }
            }
        } header: {
            Text("Aynı ebced değerine sahip esmâlar")
        }
    }

    private var tabloBolumu: some View {
        Section {
            DisclosureGroup("Ebced-i kebîr tablosu") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 6)], spacing: 6) {
                    ForEach(Self.tabloSirasi, id: \.self) { harf in
                        VStack(spacing: 1) {
                            Text(String(harf)).font(.system(size: 20))
                            Text("\(Ebced.kebirTablosu[harf] ?? 0)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(tema.ikincilMetin)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                        .background(tema.dolgu, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
                .padding(.vertical, 6)

                Text("Meşrikî tertip: أبجد هوز حطي كلمن سعفص قرشت ثخذ ضظغ")
                    .font(.caption)
                    .foregroundStyle(tema.ikincilMetin)
            }
        }
    }

    private var aciklamaBolumu: some View {
        Section {
            BilgiKarti(metin: """
            Hesapta uygulanan kurallar: harekeler ve şedde sayılmaz; hemzeli biçimler taşıyıcı harfine indirgenir \
            (أ إ آ → ا, ؤ → و, ئ → ي), müstakil hemze ء elif sayılır; tâ-i merbûta ة hâ gibi 5, elif-i maksûre ى \
            elif gibi 1 kabul edilir. Lafza-i celâlde (الله) baştaki lâmlar ismin kendisinden sayılır: 66.
            """, simge: "function")
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
        }
    }

    // MARK: - Arapça klavye

    private static let tabloSirasi: [Character] = [
        "ا","ب","ج","د","ه","و","ز","ح","ط","ي","ك","ل","م","ن",
        "س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ"
    ]

    private static let klavyeSirasi: [[Character]] = [
        ["ض","ص","ث","ق","ف","غ","ع","ه","خ","ح"],
        ["ش","س","ي","ب","ل","ا","ت","ن","م","ك"],
        ["ظ","ط","ذ","د","ز","ر","و","ة","ى","ء"]
    ]

    private var arapcaKlavye: some View {
        VStack(spacing: 6) {
            ForEach(Array(Self.klavyeSirasi.enumerated()), id: \.offset) { _, satir in
                HStack(spacing: 4) {
                    ForEach(satir, id: \.self) { harf in
                        Button {
                            metin.append(harf)
                            Haptik.paylasilan.vurus(.cokHafif)
                        } label: {
                            Text(String(harf))
                                .font(.system(size: 20))
                                .frame(maxWidth: .infinity, minHeight: 38)
                                .background(tema.kart,
                                            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            HStack(spacing: 6) {
                Button {
                    metin.append(" ")
                    Haptik.paylasilan.vurus(.cokHafif)
                } label: {
                    Image(systemName: "space")
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(tema.kart,
                                    in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    if !metin.isEmpty { metin.removeLast() }
                    Haptik.paylasilan.vurus(.hafif)
                } label: {
                    Image(systemName: "delete.left")
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(tema.kart,
                                    in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    metin = ""
                    Haptik.paylasilan.sifirlandi()
                } label: {
                    Text("Temizle")
                        .font(.footnote)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(tema.kart,
                                    in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(.bar)
    }
}

#Preview {
    EbcedGorunum().environmentObject(ZikirDepo(diskeYaz: false))
}
