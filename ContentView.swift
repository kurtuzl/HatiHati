import SwiftUI

struct ContentView: View {
    @State private var selection: Tab = .home
    @State private var newSplitFlowKey = UUID()

    enum Tab {
        case home, split, history
    }

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack {
                HomeView(goToNewSplit: { startNewSplitFlow() }, goToHistory: { selection = .history })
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
        }
        .tint(HHColor.primaryGreen)
        .onChange(of: selection) { _, newValue in
            if newValue == .split {
                newSplitFlowKey = UUID()
            }
        }
    }

    private func startNewSplitFlow() {
        newSplitFlowKey = UUID()
        selection = .split
    }
}

#Preview {
    ContentView()
        .environmentObject(SplitStore())
}
