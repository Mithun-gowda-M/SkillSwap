import SwiftUI

struct ContentView: View {
    @Environment(SkillSwapStore.self) private var store

    var body: some View {
        Group {
            if !store.isAuthenticated {
                LoginView()
            } else if !store.hasCompletedOnboarding {
                OnboardingView()
            } else {
                MainTabView()
            }
        }
    }
}
