import SwiftUI

/// Sekmeler arası yönlendirme. Liste ekranından "Tesbihte aç" denince
/// sekmenin değişebilmesi için paylaşılan küçük bir durum nesnesi.
@MainActor
final class Yonlendirme: ObservableObject {
    /// Uygulama kapatılıp açılınca aynı sekmeden devam edilsin.
    @Published var sekme: KokGorunum.Sekme =
        KokGorunum.Sekme(rawValue: UserDefaults.standard.string(forKey: "zikir.sekme") ?? "") ?? .sayac {
        didSet { UserDefaults.standard.set(sekme.rawValue, forKey: "zikir.sekme") }
    }
}

struct KokGorunum: View {
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var yonlendirme = Yonlendirme()
    @Environment(\.scenePhase) private var asama

    enum Sekme: String, Hashable { case sayac, zikirler, gun, hedefler, istatistik }

    var body: some View {
        TabView(selection: $yonlendirme.sekme) {
            SayacGorunum()
                .tabItem { Label("Tesbih", systemImage: "circle.circle") }
                .tag(Sekme.sayac)

            ZikirListesiGorunum()
                .tabItem { Label("Zikirler", systemImage: "list.bullet") }
                .tag(Sekme.zikirler)

            VirdlerGorunum()
                .tabItem { Label("Vird", systemImage: "list.number") }
                .tag(Sekme.gun)

            // Ebced hesabı sekmeden alındı (iPhone'da beşten fazla sekme
            // "Daha fazla" listesine düşüyor); artık Zikirler ekranının araç
            // çubuğunda duruyor.
            HedeflerGorunum()
                .tabItem { Label("Hedeflerim", systemImage: "target") }
                .tag(Sekme.hedefler)

            IstatistikGorunum()
                .tabItem { Label("İstatistik", systemImage: "chart.bar") }
                .tag(Sekme.istatistik)
        }
        .environmentObject(yonlendirme)
        // Tema buradan bütün alt görünümlere (sayfalar dâhil) dağıtılır.
        .environment(\.tema, depo.ayarlar.tema)
        .preferredColorScheme(depo.ayarlar.tema.renkSemasi)
        .tint(depo.ayarlar.tema.vurgu)
        .background(depo.ayarlar.tema.zemin.ignoresSafeArea())
        .onChange(of: yonlendirme.sekme) { _, _ in
            depo.acikOturumlariKapat()
        }
        .onChange(of: asama) { _, yeni in
            if yeni == .active {
                // Motor arka planda durur; öne gelince yeniden kurulmazsa
                // titreşim sessizce kaybolur.
                Haptik.paylasilan.hazirla()
                // Hatırlatmalar da burada tazelenir: kullanıcı iOS ayarlarından
                // izni değiştirmiş olabilir ve bekleyen bildirimler eskimiş olabilir.
                Task {
                    await Hatirlatmalar.paylasilan.izniOku()
                    Hatirlatmalar.paylasilan.yenidenKur(depo.hatirlaticilar) { depo.zikir($0)?.okunus }
                }
            } else {
                depo.acikOturumlariKapat()
                depo.kaydetHemen()
                Haptik.paylasilan.duraklat()
            }
        }
        .onAppear { Haptik.paylasilan.hazirla() }
    }
}
