import SwiftUI

/// Uygulama dışında çekilenleri (tespihle, uygulamayı açmayı unutarak)
/// sonradan ekleme sayfası. Sayaç ekranının devir menüsünden ve istatistik
/// ekranındaki "+" düğmesinden açılır.
///
/// Adet seçilen güne yazılır; istatistik, gün serisi ve Hedeflerim oradan
/// hesaplandığı için kendiliğinden güncellenir. "Sayaca da ekle" bugün için
/// açık başlar (sayaç kaldığı yerden devam etsin), geçmiş bir gün seçilince
/// kapanır (dünkü 500 bugünkü sayacı ve devri karıştırmasın). Bkz.
/// `ZikirDepo.sonradanEkle`.
struct SonradanEkleGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    @State private var zikirID: String
    @State private var adetMetni = ""
    @State private var tarih = Date()
    @State private var sayacaEkle = true
    @State private var seciciAcik = false

    init(zikirID: String) {
        _zikirID = State(initialValue: zikirID)
    }

    private var zikir: Zikir? { depo.zikir(zikirID) }
    private var adet: Int { Int(adetMetni) ?? 0 }
    private var bugunMu: Bool { Calendar.current.isDateInToday(tarih) }
    private var dunMu: Bool { Calendar.current.isDateInYesterday(tarih) }

    /// Hazır adetler; zikrin devri varsa "1 devir" ve "3 devir" de.
    private var hazirAdetler: [(etiket: String, deger: Int)] {
        var liste: [(String, Int)] = [("33", 33), ("99", 99), ("100", 100), ("1000", 1000)]
        if let h = zikir?.hedef, h > 0 {
            liste.insert(("3 devir · \(h * 3)", h * 3), at: 0)
            liste.insert(("1 devir · \(h)", h), at: 0)
        }
        return liste
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section("Zikir") {
                        Button {
                            seciciAcik = true
                        } label: {
                            HStack {
                                Text(zikir?.baslik ?? "Seç")
                                    .foregroundStyle(tema.metin)
                                    .lineLimit(1)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(tema.ucuncuMetin)
                            }
                        }
                    }

                    Section("Adet") {
                        TextField("Kaç tane çektin?", text: $adetMetni)
                            .keyboardType(.numberPad)
                            .font(.title3.monospacedDigit())
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(hazirAdetler, id: \.etiket) { hazir in
                                    Button(hazir.etiket) {
                                        adetMetni = "\(hazir.deger)"
                                        Haptik.paylasilan.secim()
                                    }
                                    .buttonStyle(.bordered)
                                    .font(.caption)
                                }
                            }
                        }
                    }

                    Section("Gün") {
                        HStack(spacing: 8) {
                            gunDugmesi("Bugün", secili: bugunMu) { tarih = Date() }
                            gunDugmesi("Dün", secili: dunMu) {
                                tarih = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
                            }
                            Spacer()
                        }
                        DatePicker("Tarih", selection: $tarih, in: ...Date(), displayedComponents: .date)
                            .environment(\.locale, Locale(identifier: "tr_TR"))
                    }

                    Section {
                        Toggle("Sayaca da ekle", isOn: $sayacaEkle)
                    } footer: {
                        Text(sayacaEkle
                             ? "Sayaç bu kadar ilerler, kaldığın yerden devam edersin; devir de ilerler."
                             : "Yalnızca istatistiğe ve hedeflere yazılır; sayaç ve devir olduğu gibi kalır.")
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Sonradan ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { kapat() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Ekle") { ekle() }
                        .disabled(adet <= 0 || zikir == nil)
                }
            }
            // Geçmiş bir gün seçilince sayaca ekleme kapanır, bugüne dönünce açılır.
            .onChange(of: tarih) { _, yeni in
                sayacaEkle = Calendar.current.isDateInToday(yeni)
            }
            .sheet(isPresented: $seciciAcik) {
                ZikirSeciciGorunum { secilen in zikirID = secilen.id }
            }
        }
    }

    private func gunDugmesi(_ baslik: String, secili: Bool, _ eylem: @escaping () -> Void) -> some View {
        Button(baslik) {
            eylem()
            Haptik.paylasilan.secim()
        }
        .buttonStyle(.bordered)
        .tint(secili ? tema.vurgu : .secondary)
        .font(.subheadline)
    }

    private func ekle() {
        guard let zikir, adet > 0 else { return }
        depo.sonradanEkle(zikir, adet: adet, tarih: tarih, sayacaEkle: sayacaEkle)
        Haptik.paylasilan.hedefTamamlandi()
        kapat()
    }
}
