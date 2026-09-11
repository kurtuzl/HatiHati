import SwiftUI

@main
struct HatiHatiApp: App {
    @StateObject private var store = SplitStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
