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
            Group {
                if store.hasCompletedOnboarding {
                    MainTabView()
                } else {
                    OnboardingView()
                }
            }
            .environment(store)
        }
    }
}

struct MainTabView: View {
    @Environment(SkillSwapStore.self) private var store

    var body: some View {
        TabView {
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "sparkles.rectangle.stack")
                }

            SwapsView()
                .tabItem {
                    Label("Swaps", systemImage: "arrow.triangle.2.circlepath")
                }
                .badge(store.incomingRequestsCount)

            BoardView()
                .tabItem {
                    Label("Circles", systemImage: "person.3.sequence.fill")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
        .tint(.indigo)
    }
}
