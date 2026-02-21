import SwiftUI
import SwiftData

struct ContentView: View {
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext
    @State private var showOnboarding = false
    @State private var selectedTab = 0

    private var profile: UserProfile? { profiles.first }

    // M9: Compute preferred color scheme from theme
    private var preferredColorScheme: ColorScheme? {
        guard let profile else { return nil }
        switch profile.theme {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }

    var body: some View {
        Group {
            if profile?.onboardingCompletedAt == nil {
                OnboardingView {
                    ensureProfile().onboardingCompletedAt = Date()
                }
            } else {
                mainTabView
            }
        }
        .preferredColorScheme(preferredColorScheme)
        .onAppear {
            if profiles.isEmpty {
                modelContext.insert(UserProfile())
            }
        }
    }

    @discardableResult
    private func ensureProfile() -> UserProfile {
        if let p = profiles.first { return p }
        let p = UserProfile()
        modelContext.insert(p)
        return p
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                DashboardView()
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(0)

            NavigationStack {
                AddBillView { selectedTab = 0 }
            }
            .tabItem { Label("Add Bill", systemImage: "plus.circle.fill") }
            .tag(1)

            NavigationStack {
                LearnHubView()
            }
            .tabItem { Label("Learn", systemImage: "book.fill") }
            .tag(2)

            NavigationStack {
                MoreView()
            }
            .tabItem { Label("More", systemImage: "gearshape.fill") }
            .tag(3)
        }
        .tint(ClearBillTheme.trustTeal)
    }
}
