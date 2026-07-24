#if DEBUG
import SwiftUI

/// Lets a screen be launched directly for visual checks:
/// `xcrun simctl launch <sim> com.abode.Abode -screen detail`
///
/// Debug-only, and inert unless the argument is passed.
enum DebugScreen: String {
    case onboarding, home, search, filters, detail, gallery
    case saved, tours, tour, affordability, profile
    case renterProfile, notifications, help
    case signUp, signIn, afterSignOut, afterSignIn

    /// `-focusField` opens the screen with its text field already focused, so
    /// keyboard-layout behaviour can be captured in a screenshot.
    static var focusesField: Bool {
        ProcessInfo.processInfo.arguments.contains("-focusField")
    }

    static var requested: DebugScreen? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-screen"),
              arguments.index(after: index) < arguments.endIndex
        else { return nil }
        return DebugScreen(rawValue: arguments[arguments.index(after: index)])
    }

    @ViewBuilder
    var view: some View {
        switch self {
        case .onboarding:
            OnboardingView()
        case .home, .search, .saved, .tours, .profile:
            MainTabView()
        case .filters:
            FilterSheet()
        case .detail:
            NavigationStack { ListingDetailView(listing: SampleData.alderman) }
        case .gallery:
            GalleryView(listing: SampleData.alderman)
        case .tour:
            NavigationStack { ScheduleTourView(listing: SampleData.alderman) }
        case .affordability:
            NavigationStack { AffordabilityView() }
        case .renterProfile:
            NavigationStack { RenterProfileView() }
        case .notifications:
            NavigationStack { NotificationsView() }
        case .help:
            NavigationStack { HelpView() }
        case .signUp:
            NavigationStack { AuthView(mode: .signUp) }
        case .signIn:
            NavigationStack { AuthView(mode: .signIn) }
        case .afterSignOut, .afterSignIn:
            AppFlow()
        }
    }

    /// Which tab the harness should select for the tab-hosted screens.
    var tab: AbodeTab? {
        switch self {
        case .home: .home
        case .search: .search
        case .saved: .saved
        case .tours: .tours
        case .profile: .you
        default: nil
        }
    }

    /// Some screens are only interesting with data behind them.
    func seed(_ state: inout AppState) {
        if self == .afterSignOut {
            // Land somewhere deep first, so the test proves signOut resets it.
            state.selectedTab = .you
            state.signOut()
        }
        if self == .afterSignIn {
            // Deep in the profile tab, as you would be when signing out.
            state.selectedTab = .you
            state.signOut()
            state.signIn(name: "Ada Lovelace", email: "ada@post.com")
        }
        if self == .tours {
            state.requestTour(
                listing: SampleData.alderman,
                kind: .inPerson,
                weekday: "Fri",
                dayNumber: 25,
                time: "11:30",
                note: "Hoping to see the garden room"
            )
            state.toast = nil
        }
    }
}
#endif
