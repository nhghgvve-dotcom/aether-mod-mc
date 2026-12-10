import SwiftUI

@main
struct ChaosMenuApp: App {
    @StateObject private var store = PresetStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
