import SwiftUI
import FirebaseCore

@main
struct HatiHatiApp: App {
    @StateObject private var store: SplitStore

    init() {
        // Configured in code (instead of GoogleService-Info.plist) so the
        // project needs no extra bundle resource. Values come straight from
        // the Firebase console for project "hatihati-49a51".
        let options = FirebaseOptions(
            googleAppID: "1:960157903235:ios:1bf8f3758929427a0e6eb6",
            gcmSenderID: "960157903235"
        )
        options.apiKey = "AIzaSyBGWBn1P4MNW6YuMHYdlNxS0TWjZgk5_RA"
        options.projectID = "hatihati-49a51"
        options.bundleID = "com.hatihati.app"
        options.storageBucket = "hatihati-49a51.firebasestorage.app"
        FirebaseApp.configure(options: options)

        _store = StateObject(wrappedValue: SplitStore())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
        }
    }
}
