import SwiftUI
import TipKit

@main
struct SkillSwapApp: App {
    @State private var store = SkillSwapStore()

    init() {
        try? Tips.configure([
            .displayFrequency(.immediate),
            .datastoreLocation(.applicationDefault)
        ])
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
                #if os(macOS)
                .frame(minWidth: 760, minHeight: 600)
                #endif
        }
    }
}

struct MainTabView: View {
    @Environment(SkillSwapStore.self) private var store

    var body: some View {
        @Bindable var bindableStore = store

        TabView(selection: $bindableStore.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(AppTab.home)

            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "magnifyingglass")
                }
                .tag(AppTab.discover)

            SwapsView()
                .tabItem {
                    Label("Swaps", systemImage: "arrow.triangle.2.circlepath")
                }
                .badge(store.incomingRequestsCount)
                .tag(AppTab.swaps)

            BoardView()
                .tabItem {
                    Label("Circles", systemImage: "person.3.sequence.fill")
                }
                .tag(AppTab.circles)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
                .tag(AppTab.profile)
        }
        .tint(.indigo)
    }
}
