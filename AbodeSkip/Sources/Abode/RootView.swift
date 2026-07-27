import SwiftUI

struct RootView: View {
    @State var state = AppState()

    var body: some View {
        AppFlow()
            .environment(state)
            .tint(DS.Colors.accent)
            .dismissesKeyboardOnTap()
            .preferredColorScheme(.light)
    }
}

/// Signed in or not. Signing out returns to the welcome plate; both auth
/// screens push from there.
struct AppFlow: View {
    @Environment(AppState.self) var state

    var body: some View {
        if state.hasOnboarded {
            MainTabView()
        } else {
            NavigationStack { OnboardingView() }
        }
    }
}

struct MainTabView: View {
    @Environment(AppState.self) var state
    // Bumped when the active tab is re-tapped; used as the pane's `.id` so its
    // NavigationStack is recreated, popping any pushed screens back to root.
    // Not `private`: SkipFuse can't bridge a private @State to Android.
    @State var navToken = 0

    var body: some View {
        @Bindable var state = state

        VStack(spacing: 0) {
            // Only the active tab is rendered. Keeping all five view trees alive
            // at once overflows SkipFuse's generic-metadata instantiation on
            // Android (a native stack-overflow segfault), so each tab is built
            // on demand. Navigation state resets when you leave a tab — an
            // acceptable trade for not crashing.
            ZStack {
                switch state.selectedTab {
                case .home: NavigationStack { HomeView() }
                case .search: NavigationStack { SearchView() }
                case .saved: NavigationStack { SavedView() }
                case .tours: NavigationStack { ToursView() }
                case .you: NavigationStack { ProfileView() }
                }
            }
            .id("\(state.selectedTab)-\(navToken)")
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            AbodeTabBar(selection: $state.selectedTab) {
                // Re-tapped the active tab → pop that stack to its root.
                navToken += 1
            }
        }
        .background(DS.Colors.bg)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .overlay(alignment: .bottom) { toast }
    }

    @ViewBuilder
    private var toast: some View {
        if let message = state.toast {
            Text(message)
                .font(.prose(13))
                .foregroundStyle(DS.Colors.bg)
                .padding(.horizontal, DS.Space.s4)
                .padding(.vertical, DS.Space.s2)
                .background(DS.Colors.neutral900.opacity(0.94), in: Capsule())
                .elevationMD()
                .padding(.bottom, 78)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                .allowsHitTesting(false)
                .animation(.spring(response: 0.3, dampingFraction: 0.85), value: message)
        }
    }
}

struct AbodeTabBar: View {
    @Binding var selection: AbodeTab
    /// Called when the already-selected tab is tapped again.
    var onReselect: () -> Void = {}

    private struct Item {
        var tab: AbodeTab
        var title: String
        var symbol: String
        var selectedSymbol: String?
    }

    private let items: [Item] = [
        .init(tab: .home, title: "Home", symbol: "house", selectedSymbol: nil),
        .init(tab: .search, title: "Search", symbol: "magnifyingglass", selectedSymbol: nil),
        .init(tab: .saved, title: "Saved", symbol: "heart", selectedSymbol: "heart.fill"),
        .init(tab: .tours, title: "Tours", symbol: "calendar", selectedSymbol: nil),
        .init(tab: .you, title: "You", symbol: "person", selectedSymbol: nil),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.tab) { item in
                let isSelected = selection == item.tab
                Button {
                    if isSelected {
                        onReselect()
                    } else {
                        selection = item.tab
                    }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: isSelected ? (item.selectedSymbol ?? item.symbol) : item.symbol)
                            .font(.system(size: 19, weight: .light))
                        Text(item.title)
                            .font(.prose(9))
                            .tracking(0.54)
                            .textCase(.uppercase)
                    }
                    .foregroundStyle(isSelected ? DS.Colors.accent : DS.Colors.ink(0.42))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 9)
        .padding(.horizontal, 6)
        .padding(.bottom, 6)
        .background(DS.Colors.bg)
        .overlay(alignment: .top) { Rule() }
    }
}
