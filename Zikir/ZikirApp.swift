import SwiftUI

#if DEBUG
/// Açılış ölçümü. Swift'te global `let` tembeldir: ilk okunduğu anda kurulur,
/// bu da uygulamanın kendi kodunun ilk çalıştığı an demektir.
let uygulamaBaslangici = CFAbsoluteTimeGetCurrent()

/// Açılışın hangi aşamasında olduğumuzu konsola yazar. Yalnızca hata
/// ayıklama derlemesinde vardır; ürüne çıkmaz.
func acilisiYaz(_ nerede: String) {
    let ms = Int((CFAbsoluteTimeGetCurrent() - uygulamaBaslangici) * 1000)
    print("[Zikir] \(nerede): +\(ms) ms")
}

/// Tek bir işin ne kadar sürdüğünü yazar.
func sureyiYaz(_ ne: String, _ baslangic: CFAbsoluteTime) {
    let ms = Int((CFAbsoluteTimeGetCurrent() - baslangic) * 1000)
    print("[Zikir] \(ne): \(ms) ms sürdü")
}
#endif

@main
struct ZikirApp: App {
    @StateObject private var depo = ZikirDepo()

    var body: some Scene {
        WindowGroup {
            KokGorunum()
                .environmentObject(depo)
        }
    }
}
