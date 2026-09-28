import SwiftUI
import Charts

struct IstatistikGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @State private var aralik: Aralik = .otuzGun
    @State private var ekleAcik = false

    enum Aralik: String, CaseIterable, Identifiable {
        case yediGun = "7 gün"
        case otuzGun = "30 gün"
        case doksanGun = "90 gün"

        var id: String { rawValue }
        var gunSayisi: Int {
            switch self {
            case .yediGun: return 7
            case .otuzGun: return 30
            case .doksanGun: return 90
            }
        }
    }

    private var gunler: [(tarih: Date, adet: Int)] { depo.sonGunler(aralik.gunSayisi) }
    private var dagilim: [(zikir: Zikir, adet: Int)] { Array(depo.dagilim(sonGunSayisi: aralik.gunSayisi).prefix(8)) }
    private var enYuksek: Int { max(dagilim.first?.adet ?? 1, 1) }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    ozetBolumu
                    grafikBolumu
                    if !dagilim.isEmpty { dagilimBolumu }
                    if !depo.oturumlar.isEmpty { gecmisBolumu }
            
                }
                .temaliSatir(tema)
            }
            .listStyle(.insetGrouped)
            .temaliListe(tema)
            .navigationTitle("İstatistik")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        ekleAcik = true
                    } label: {
                        Label("Kayıt ekle", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $ekleAcik) {
                SonradanEkleGorunum(zikirID: depo.seciliZikirID)
            }
        }
    }

    // MARK: - Özet

    private var ozetBolumu: some View {
        Section {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                IstatistikKutusu(baslik: "Bugün", deger: bicim(depo.bugunToplami), simge: "sun.max")
                IstatistikKutusu(baslik: "Son 7 gün", deger: bicim(depo.araToplam(gunSayisi: 7)), simge: "calendar")
                IstatistikKutusu(baslik: "Son 30 gün", deger: bicim(depo.araToplam(gunSayisi: 30)), simge: "calendar.badge.clock")
                IstatistikKutusu(baslik: "Toplam", deger: bicim(depo.genelToplam), simge: "infinity")
                IstatistikKutusu(
                    baslik: "Güncel seri",
                    deger: "\(depo.seri)",
                    altBaslik: depo.seri == 1 ? "gün" : "gün üst üste",
                    simge: "flame"
                )
                IstatistikKutusu(
                    baslik: "En uzun seri",
                    deger: "\(depo.enUzunSeri)",
                    altBaslik: "gün",
                    simge: "trophy"
                )
            }
            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
            .listRowBackground(Color.clear)
        }
    }

    // MARK: - Grafik

    private var grafikBolumu: some View {
        Section {
            Picker("Aralık", selection: $aralik) {
                ForEach(Aralik.allCases) { secim in Text(secim.rawValue).tag(secim) }
            }
            .pickerStyle(.segmented)

            if gunler.allSatisfy({ $0.adet == 0 }) {
                Text("Bu aralıkta henüz kayıt yok.")
                    .font(.footnote)
                    .foregroundStyle(tema.ikincilMetin)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 40)
            } else {
                Chart {
                    ForEach(gunler, id: \.tarih) { gun in
                        BarMark(
                            x: .value("Gün", gun.tarih, unit: .day),
                            y: .value("Zikir", gun.adet)
                        )
                        .foregroundStyle(tema.vurgu.gradient)
                        .cornerRadius(2)
                    }

                    if ortalama > 0 {
                        RuleMark(y: .value("Ortalama", ortalama))
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                            .foregroundStyle(tema.ikincilMetin)
                            .annotation(position: .top, alignment: .leading) {
                                Text("ort. \(Int(ortalama))")
                                    .font(.caption2)
                                    .foregroundStyle(tema.ikincilMetin)
                            }
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.day().month(.narrow))
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: .automatic(desiredCount: 4))
                }
                .frame(height: 190)
                .padding(.vertical, 6)
            }
        } header: {
            Text("Günlük dağılım")
        } footer: {
            if !gunler.allSatisfy({ $0.adet == 0 }) {
                Text("Aralık toplamı: \(bicim(gunler.reduce(0) { $0 + $1.adet })) zikir · günlük ortalama \(Int(ortalama))")
            }
        }
    }

    private var ortalama: Double {
        guard !gunler.isEmpty else { return 0 }
        return Double(gunler.reduce(0) { $0 + $1.adet }) / Double(gunler.count)
    }

    // MARK: - Dağılım

    private var dagilimBolumu: some View {
        Section("En çok çekilenler · son \(aralik.rawValue)") {
            ForEach(dagilim, id: \.zikir.id) { kayit in
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(kayit.zikir.baslik)
                            .font(.subheadline)
                            .lineLimit(1)
                        Spacer()
                        Text(bicim(kayit.adet))
                            .font(.subheadline.monospacedDigit().weight(.medium))
                            .foregroundStyle(tema.vurgu)
                    }
                    GeometryReader { olcu in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(tema.dolgu)
                            Capsule()
                                .fill(tema.vurgu.opacity(0.75))
                                .frame(width: olcu.size.width * (Double(kayit.adet) / Double(enYuksek)))
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.vertical, 3)
            }
        }
    }

    // MARK: - Geçmiş

    private var gecmisBolumu: some View {
        Section {
            ForEach(depo.oturumlar.prefix(15)) { oturum in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(oturum.zikirAdi)
                            .font(.subheadline)
                            .lineLimit(1)
                        Text(oturum.bitis.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2)
                            .foregroundStyle(tema.ikincilMetin)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(oturum.adet)")
                            .font(.subheadline.monospacedDigit().weight(.medium))
                        if oturum.elleMi {
                            Label("elle", systemImage: "pencil")
                                .font(.caption2)
                                .foregroundStyle(tema.ikincilMetin)
                        } else if oturum.hedefeUlasti {
                            Label("hedef", systemImage: "checkmark.seal.fill")
                                .font(.caption2)
                                .foregroundStyle(.green)
                        } else if oturum.hedef > 0 {
                            Text("/ \(oturum.hedef)")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(tema.ikincilMetin)
                        }
                    }
                }
                .swipeActions {
                    if oturum.elleMi {
                        Button(role: .destructive) {
                            depo.elleKaydiSil(oturum)
                        } label: {
                            Label("Sil", systemImage: "trash")
                        }
                    }
                }
            }
        } header: {
            Text("Son oturumlar")
        } footer: {
            Text("✎ elle: sonradan eklenen kayıt. Yanlışsa sola kaydırıp silebilirsin; o günün toplamından düşer.")
        }
    }

    // MARK: - Yardımcı

    private func bicim(_ sayi: Int) -> String {
        let bicimlendirici = NumberFormatter()
        bicimlendirici.numberStyle = .decimal
        bicimlendirici.locale = Locale(identifier: "tr_TR")
        return bicimlendirici.string(from: NSNumber(value: sayi)) ?? "\(sayi)"
    }
}

#Preview {
    IstatistikGorunum().environmentObject(ZikirDepo(diskeYaz: false))
}
