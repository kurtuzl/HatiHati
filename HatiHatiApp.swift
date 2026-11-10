import SwiftUI
import FirebaseCore

@main
struct HatiHatiApp: App {
    @StateObject private var store: SplitStore

    init() {
        FirebaseApp.configure()
        _store = StateObject(wrappedValue: SplitStore())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
