import SwiftUI

/// Sekmeler arası yönlendirme. Liste ekranından "Zikirmatikte aç" denince
/// sekmenin değişebilmesi için paylaşılan küçük bir durum nesnesi.
@MainActor
final class Yonlendirme: ObservableObject {
    @Published var sekme: KokGorunum.Sekme = .sayac
}

struct KokGorunum: View {
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var yonlendirme = Yonlendirme()
    @Environment(\.scenePhase) private var asama

    enum Sekme: Hashable { case sayac, zikirler, gun, ebced, istatistik }

    var body: some View {
        TabView(selection: $yonlendirme.sekme) {
            SayacGorunum()
                .tabItem { Label("Zikirmatik", systemImage: "circle.circle") }
                .tag(Sekme.sayac)

            ZikirListesiGorunum()
                .tabItem { Label("Zikirler", systemImage: "list.bullet") }
                .tag(Sekme.zikirler)

            GunGorunum()
                .tabItem { Label("Günün Virdi", systemImage: "calendar") }
                .tag(Sekme.gun)

            EbcedGorunum()
                .tabItem { Label("Ebced", systemImage: "number.square") }
                .tag(Sekme.ebced)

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
            } else {
                depo.acikOturumlariKapat()
                depo.kaydetHemen()
                Haptik.paylasilan.duraklat()
            }
        }
        .onAppear {
            #if DEBUG
            acilisiYaz("kök görünüm göründü")
            #endif
            Haptik.paylasilan.hazirla()
            #if DEBUG
            acilisiYaz("titreşim hazır")
            #endif
        }
    }
}
