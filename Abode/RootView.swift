import SwiftUI

struct RootView: View {
    @State private var state = AppState()

    var body: some View {
        Group {
            #if DEBUG
            if let screen = DebugScreen.requested {
                screen.view.onAppear {
                    state.hasOnboarded = true
                    if let tab = screen.tab { state.selectedTab = tab }
                    screen.seed(&state)
                }
            } else {
                AppFlow()
            }
            #else
            AppFlow()
            #endif
        }
        .environment(state)
        .tint(DS.Colors.accent)
        // Tapping away from a field puts the keyboard away, everywhere.
        .dismissesKeyboardOnTap()
        // The system ships light-only; the two dark screens are painted scrims,
        // not a second colour scheme.
        .preferredColorScheme(.light)
    }
}

/// Signed in or not. Kept separate from `RootView` so the debug harness can
/// render the real branch rather than a stand-in — signing out and checking
/// where you land is then an honest test.
struct AppFlow: View {
    @Environment(AppState.self) private var state

    var body: some View {
        if state.hasOnboarded {
            MainTabView()
        } else {
            // Signing out returns here, to the welcome plate — not into the app
            // and not straight to a form. Both auth screens push from here.
            NavigationStack { OnboardingView() }
        }
    }
}

struct MainTabView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        @Bindable var state = state

        VStack(spacing: 0) {
            // Deliberately not a `TabView`. On iOS 26 the native tab bar renders
            // as a floating capsule that `.toolbar(.hidden, for: .tabBar)` does
            // not fully suppress, and it showed through over the content. Each
            // tab is kept alive here so navigation state survives switching.
            ZStack {
                pane(.home) { HomeView() }
                pane(.search) { SearchView() }
                pane(.saved) { SavedView() }
                pane(.tours) { ToursView() }
                pane(.you) { ProfileView() }
            }

            AbodeTabBar(selection: $state.selectedTab)
        }
        .background(DS.Colors.bg)
        // The tab bar stays put when a keyboard appears, as a native tab bar
        // does — the keyboard slides over it. Without this the whole stack is
        // shrunk by keyboard avoidance and the bar rides up above the keys.
        // Screens with a field low on the page scroll it into view themselves.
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

    @ViewBuilder
    private func pane<Content: View>(
        _ tab: AbodeTab,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let isActive = state.selectedTab == tab

        NavigationStack { content() }
            .opacity(isActive ? 1 : 0)
            .allowsHitTesting(isActive)
            .accessibilityHidden(!isActive)
            .zIndex(isActive ? 1 : 0)
    }
}

struct AbodeTabBar: View {
    @Binding var selection: AbodeTab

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
                    selection = item.tab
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
                    .contentShape(Rectangle())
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

#Preview {
    RootView()
}
