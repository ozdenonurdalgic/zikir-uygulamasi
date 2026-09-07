import SwiftUI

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
