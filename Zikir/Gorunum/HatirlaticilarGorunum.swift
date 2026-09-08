import SwiftUI

/// Hatırlatmaların listesi ve düzenlenmesi. Ayarlar → Hatırlatmalar.
struct HatirlaticilarGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var servis = Hatirlatmalar.paylasilan

    @State private var duzenlenen: Hatirlatici?
    @State private var yeniAcik = false

    var body: some View {
        List {
            Group {
                izinBolumu

                Section {
                    if depo.hatirlaticilar.isEmpty {
                        Text("Henüz hatırlatma yok.")
                            .font(.footnote)
                            .foregroundStyle(tema.ikincilMetin)
                    } else {
                        ForEach(depo.hatirlaticilar) { hatirlatici in
                            satir(hatirlatici)
                        }
                        .onDelete { indeksler in
                            depo.hatirlaticiSil(indeksler)
                            kur()
                        }
                    }

                    Button {
                        yeniAcik = true
                    } label: {
                        Label("Hatırlatma ekle", systemImage: "plus")
                    }
                } header: {
                    Text("Hatırlatmalar")
                } footer: {
                    Text("Bildirim metni, bildirim **kurulurken** yazılır; çaldığı anda hesaplanmaz. Bu yüzden \"hedefine 40 kaldı\" gibi o âna ait bir sayı yazılamıyor — yazılsa çaldığında yanlış olurdu.")
                }

                if servis.kurulamayan > 0 {
                    Section {
                        Text("\(servis.kurulamayan) hatırlatma kurulamadı: iOS aynı anda en fazla 64 bekleyen bildirim tutar. Gün sayısını azaltmayı dene.")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
            }
            .temaliSatir(tema)
        }
        .listStyle(.insetGrouped)
        .temaliListe(tema)
        .navigationTitle("Hatırlatmalar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { EditButton() } }
        .sheet(isPresented: $yeniAcik) {
            HatirlaticiDuzenle(hatirlatici: Hatirlatici()) { yeni in
                depo.hatirlaticiEkle(yeni)
                kur()
            }
        }
        .sheet(item: $duzenlenen) { mevcut in
            HatirlaticiDuzenle(hatirlatici: mevcut) { guncel in
                depo.hatirlaticiGuncelle(guncel)
                kur()
            }
        }
        .task { await servis.izniOku() }
    }

    // MARK: - Parçalar

    @ViewBuilder
    private var izinBolumu: some View {
        switch servis.izin {
        case .sorulmadi:
            Section {
                Button {
                    Task {
                        await servis.izinIste()
                        kur()
                    }
                } label: {
                    Label("Bildirimlere izin ver", systemImage: "bell.badge")
                }
            } footer: {
                Text("Hatırlatmaların çalması için bildirim izni gerekiyor. Uygulama başka hiçbir izin istemiyor.")
            }
        case .reddedildi:
            Section {
                Label("Bildirimler kapalı", systemImage: "bell.slash")
                    .foregroundStyle(.orange)
            } footer: {
                Text("Bildirim izni reddedilmiş. Kurduğun hatırlatmalar çalmaz. Ayarlar → Tesbih → Bildirimler'den açabilirsin.")
            }
        case .sessiz:
            Section {
                Label("Bildirimler sessiz izinle çalışıyor", systemImage: "bell.badge")
                    .foregroundStyle(tema.ikincilMetin)
            }
        case .verildi:
            EmptyView()
        }
    }

    /// Satırın kendisi düzenlemeyi açar, sağdaki anahtar açıp kapatır.
    /// Anahtar bilerek düğmenin **dışında**: iç içe olsalardı dokunuşlar
    /// birbirini yerdi.
    private func satir(_ hatirlatici: Hatirlatici) -> some View {
        HStack(spacing: 12) {
            Button {
                duzenlenen = hatirlatici
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: hatirlatici.tur.simge)
                        .foregroundStyle(hatirlatici.acik ? tema.vurgu : tema.ucuncuMetin)
                        .frame(width: 22)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(hatirlatici.saatMetni)
                            .font(.title3.monospacedDigit().weight(.medium))
                            .foregroundStyle(hatirlatici.acik ? tema.metin : tema.ucuncuMetin)
                        Text("\(hatirlatici.gunMetni) · \(baslik(hatirlatici))")
                            .font(.caption)
                            .foregroundStyle(tema.ikincilMetin)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Toggle("", isOn: Binding(
                get: { hatirlatici.acik },
                set: { yeni in
                    var kopya = hatirlatici
                    kopya.acik = yeni
                    depo.hatirlaticiGuncelle(kopya)
                    kur()
                }
            ))
            .labelsHidden()
        }
        .padding(.vertical, 2)
    }

    private func baslik(_ hatirlatici: Hatirlatici) -> String {
        if hatirlatici.tur == .zikir, let id = hatirlatici.zikirID,
           let zikir = depo.zikir(id) {
            return zikir.okunus
        }
        return hatirlatici.tur.baslik
    }

    private func kur() {
        servis.yenidenKur(depo.hatirlaticilar) { id in depo.zikir(id)?.okunus }
    }
}

// MARK: - Düzenleme sayfası

struct HatirlaticiDuzenle: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    @State private var taslak: Hatirlatici
    private let kaydet: (Hatirlatici) -> Void

    init(hatirlatici: Hatirlatici, kaydet: @escaping (Hatirlatici) -> Void) {
        _taslak = State(initialValue: hatirlatici)
        self.kaydet = kaydet
    }

    private var vakit: Binding<Date> {
        Binding(
            get: {
                var parca = DateComponents()
                parca.hour = taslak.saat
                parca.minute = taslak.dakika
                return Calendar.current.date(from: parca) ?? Date()
            },
            set: { yeni in
                let parca = Calendar.current.dateComponents([.hour, .minute], from: yeni)
                taslak.saat = parca.hour ?? 0
                taslak.dakika = parca.minute ?? 0
            }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        DatePicker("Saat", selection: vakit, displayedComponents: .hourAndMinute)
                    }

                    Section("Günler") {
                        Toggle("Her gün", isOn: Binding(
                            get: { taslak.herGun },
                            set: { hepsi in taslak.gunler = hepsi ? [] : [2, 3, 4, 5, 6] }
                        ))
                        if !taslak.herGun {
                            ForEach(1...7, id: \.self) { gun in
                                Button {
                                    if taslak.gunler.contains(gun) {
                                        taslak.gunler.remove(gun)
                                    } else {
                                        taslak.gunler.insert(gun)
                                    }
                                    if taslak.gunler.isEmpty { taslak.gunler = [gun] }
                                } label: {
                                    HStack {
                                        Text(GunVirdi.gunAdlari[gun] ?? "")
                                            .foregroundStyle(tema.metin)
                                        Spacer()
                                        if taslak.gunler.contains(gun) {
                                            Image(systemName: "checkmark")
                                                .foregroundStyle(tema.vurgu)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    Section("Ne için") {
                        Picker("Tür", selection: $taslak.tur) {
                            ForEach(HatirlatmaTuru.allCases) { tur in
                                Label(tur.baslik, systemImage: tur.simge).tag(tur)
                            }
                        }
                        if taslak.tur == .zikir {
                            Picker("Zikir", selection: Binding(
                                get: { taslak.zikirID ?? depo.seciliZikirID },
                                set: { taslak.zikirID = $0 }
                            )) {
                                ForEach(depo.tumZikirler) { zikir in
                                    Text(zikir.okunus).tag(zikir.id)
                                }
                            }
                        }
                    }

                    Section {
                        TextField(taslak.tur.varsayilanMetin, text: $taslak.metin, axis: .vertical)
                            .lineLimit(1...3)
                    } header: {
                        Text("Metin")
                    } footer: {
                        Text("Boş bırakırsan türün kendi metni kullanılır.")
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Hatırlatma")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { kapat() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") {
                        if taslak.tur == .zikir, taslak.zikirID == nil {
                            taslak.zikirID = depo.seciliZikirID
                        }
                        kaydet(taslak)
                        Haptik.paylasilan.secim()
                        kapat()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack { HatirlaticilarGorunum() }
        .environmentObject(ZikirDepo(diskeYaz: false))
}
