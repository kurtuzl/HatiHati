import SwiftUI

/// Decides what a person sees: Welcome the first time, then Log In /
/// Create Account, then the main tabs once they're signed in.
struct RootView: View {
    @EnvironmentObject var store: SplitStore

    var body: some View {
        ZStack {
            if store.isLoggedIn {
                ContentView()
                    .transition(.opacity)
            } else if !store.hasSeenWelcome {
                WelcomeView(
                    onCreateAccount: { leaveWelcome(to: .signup) },
                    onLogIn: { leaveWelcome(to: .login) }
                )
                .transition(.opacity)
            } else {
                AuthView()
                    .transition(.asymmetric(
                        insertion: .offset(y: 28).combined(with: .opacity),
                        removal: .opacity
                    ))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.isLoggedIn)
        .animation(.spring(response: 0.5, dampingFraction: 0.86), value: store.hasSeenWelcome)
    }

    private func leaveWelcome(to mode: AuthMode) {
        store.authMode = mode
        store.hasSeenWelcome = true
    }
}

struct ContentView: View {
    @EnvironmentObject var store: SplitStore
    @State private var selection: Tab = .home
    @State private var newSplitFlowKey = UUID()

    enum Tab {
        case home, split, history, settings
    }

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                HomeView(
                    goToNewSplit: { startNewSplitFlow() },
                    goToHistory: { selection = .history },
                    goToSettings: { selection = .settings }
                )
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(Tab.home)

            NewSplitFlowView(onFinished: { selection = .home })
                .id(newSplitFlowKey)
                .tabItem { Label("Split", systemImage: "plus.circle.fill") }
                .tag(Tab.split)

            NavigationStack {
                HistoryView()
            }
            .tabItem { Label("History", systemImage: "clock.fill") }
            .tag(Tab.history)

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("Settings", systemImage: "slider.horizontal.3") }
            .tag(Tab.settings)
        }
        .tint(HHColor.primaryGreen)
        .onChange(of: selection) { _, newValue in
            if newValue == .split {
                newSplitFlowKey = UUID()
            }
        }
        // Shown above the tab bar so the whole screen dims behind it.
        .overlay {
            if store.isDeleteAccountPresented {
                DeleteAccountDialog()
                    .transition(.opacity)
            }
        }
    }

    private func startNewSplitFlow() {
        newSplitFlowKey = UUID()
        selection = .split
    }
}

#Preview("Signed in") {
    let store = SplitStore()
    store.isLoggedIn = true
    return ContentView()
        .environmentObject(store)
}

#Preview("First launch") {
    RootView()
        .environmentObject(SplitStore())
}
