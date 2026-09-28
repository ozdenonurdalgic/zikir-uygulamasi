import SwiftUI

// MARK: - Fon sesi (bütün modlar)

/// Fonda dönen ses (yağmur, kuş) artık yalnız zen'de değil; sayaç, zen,
/// metronom, taş ve vird ekranlarının hepsinde. Seçim ve seviye ortak
/// (`zenArkaSes`, `zenArkaSeviye` — adları eski kayıtlarla uyum için kaldı).
///
/// Her ekran `.fonSesi()` ile görünürken sesi **ister**, kaybolurken
/// **bırakır**; ses son istek kalkınca susar (`StokSesCalar.fonIste/fonBirak`).
/// Böylece sayaçtan zen'e geçerken ses kesilmez, zen'den dönünce de sürer.
extension View {
    func fonSesi() -> some View { modifier(FonSesiIstegi()) }
}

private struct FonSesiIstegi: ViewModifier {
    @EnvironmentObject private var depo: ZikirDepo

    func body(content: Content) -> some View {
        content
            .onAppear {
                StokSesCalar.paylasilan.fonIste(depo.ayarlar.zenArkaSes, seviye: depo.ayarlar.zenArkaSeviye)
            }
            .onDisappear {
                StokSesCalar.paylasilan.fonBirak()
            }
    }
}

/// Fon sesi düğmesi: tam ekran modların (zen, metronom, taş) köşesindeki soluk,
/// 44 punto dokunma alanlı hoparlör; dokununca seçim sayfası açılır.
/// Gezinme çubuklu ekranlar (sayaç, vird) sayfayı kendileri açar — araç
/// çubuğunun içinden sayfa açmak yandaki düğmelerin dokunuşunu bozabiliyor.
struct FonSesiDugmesi: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo

    @State private var acik = false

    private var simge: String {
        depo.ayarlar.zenArkaSes == .kapali ? "speaker.slash" : "speaker.wave.2"
    }

    var body: some View {
        Button {
            acik = true
            Haptik.paylasilan.secim()
        } label: {
            Image(systemName: simge)
                .font(.system(size: 15))
                .foregroundStyle(tema.ucuncuMetin)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Fon sesi")
        .sheet(isPresented: $acik) {
            FonSesiSayfasi()
                .environmentObject(depo)
                .environment(\.tema, tema)
        }
    }
}

/// Fon sesi seçimi ve seviyesi. Ayarlar ekranına gitmeye gerek kalmasın diye
/// her modun köşesinden açılır.
struct FonSesiSayfasi: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    var body: some View {
        NavigationStack {
            List {
                Group {
                    Section {
                        ForEach(ArkaSes.allCases) { ses in
                            Button {
                                depo.ayarlar.zenArkaSes = ses
                                StokSesCalar.paylasilan.arkaBaslat(ses, seviye: depo.ayarlar.zenArkaSeviye)
                                Haptik.paylasilan.secim()
                            } label: {
                                HStack {
                                    Text(ses.baslik).foregroundStyle(tema.metin)
                                    Spacer()
                                    if depo.ayarlar.zenArkaSes == ses {
                                        Image(systemName: "checkmark").foregroundStyle(tema.vurgu)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        Text("Fon sesi")
                    } footer: {
                        Text("Bütün modlarda fonda çalar. Kayıt dikişsiz döngü olacak şekilde üretildi; sonu başına bağlanır, kesinti duyulmaz.")
                    }

                    if depo.ayarlar.zenArkaSes != .kapali {
                        Section("Seviye") {
                            Slider(value: $depo.ayarlar.zenArkaSeviye, in: 0...1)
                                .onChange(of: depo.ayarlar.zenArkaSeviye) { _, yeni in
                                    StokSesCalar.paylasilan.arkaSeviye(yeni)
                                }
                        }
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Fon sesi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { kapat() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
