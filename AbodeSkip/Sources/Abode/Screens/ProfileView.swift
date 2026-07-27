import SwiftUI

enum ProfileRoute: Hashable {
    case renterProfile, affordability, notifications, help
}

/// 1j — Profile: the account.
struct ProfileView: View {
    @Environment(AppState.self) var state
    @State var listingAlerts = true
    @State var confirmingSignOut = false

    var body: some View {
        // Sections are extracted into their own View structs. On Android this
        // isn't cosmetic: a single deep body overflows SkipFuse's generic
        // metadata instantiation (a native stack-overflow), and splitting the
        // type tree into shallower pieces keeps it under the limit.
        VStack(spacing: 0) {
            header
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ProfileAccountSection(pendingNote: pendingNote)
                    ProfilePreferencesSection(listingAlerts: $listingAlerts)

                    AbodeButton(title: "Sign out", style: .secondary, block: true) {
                        confirmingSignOut = true
                    }
                    .padding(.top, 22)

                    Text("Abode · v2.4 · Brooklyn")
                        .font(.prose(11))
                        .foregroundStyle(DS.Colors.ink(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 14)
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 16)
            }
        }
        .background(DS.Colors.bg, ignoresSafeAreaEdges: .top)
        .hideNavigationBar()
        .navigationDestination(for: ProfileRoute.self) { route in
            ProfileDestination(route: route)
        }
        .confirmationDialog("Sign out of Abode?", isPresented: $confirmingSignOut, titleVisibility: .visible) {
            Button("Sign out", role: .destructive) { state.signOut() }
            Button("Cancel", role: .cancel) {}
        }
    }

    private var pendingNote: String? {
        let pending = state.pendingTours.count
        return pending == 0 ? nil : "· \(pending) pending"
    }

    private var header: some View {
        HStack(spacing: 14) {
            Plate(cornerRadius: 30, matWidth: 3) {
                PlateImage(gradient: SampleData.agent.gradient)
            }
            .frame(width: 60, height: 60)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 0) {
                Text(state.accountName)
                    .font(.serifDisplay(24))
                    .foregroundStyle(DS.Colors.text)
                Text(state.accountEmail)
                    .font(.prose(12.5))
                    .foregroundStyle(DS.Colors.ink(0.6))
                Text("Renter profile · 82% complete")
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.accent)
                    .padding(.top, 3)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 22)
        .padding(.top, 4)
        .padding(.bottom, 16)
        .overlay(alignment: .bottom) { Rule() }
    }
}

/// The Account section — extracted to keep the Profile type tree shallow.
struct ProfileAccountSection: View {
    @Environment(AppState.self) var state
    var pendingNote: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker("Account").padding(.top, 6).padding(.bottom, 4)

            VStack(spacing: 0) {
                Rule()

                NavigationLink(value: ProfileRoute.renterProfile) {
                    NavigationRow(title: "Renter profile & documents")
                }
                .buttonStyle(.plain)

                Button {
                    state.savedSegment = .searches
                    state.selectedTab = .saved
                } label: {
                    NavigationRow(title: "Saved searches", trailingNote: "· \(state.savedSearches.count)")
                }
                .buttonStyle(.plain)

                Button {
                    state.selectedTab = .tours
                } label: {
                    NavigationRow(title: "Tour requests", trailingNote: pendingNote, noteIsAccent: true)
                }
                .buttonStyle(.plain)

                // Not in the design: the affordability screen (1i) is drawn but
                // never given an entry point, so it hangs here.
                NavigationLink(value: ProfileRoute.affordability) {
                    NavigationRow(title: "What you can carry")
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// The Preferences section.
struct ProfilePreferencesSection: View {
    @Binding var listingAlerts: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker("Preferences").padding(.top, 20).padding(.bottom, 4)

            VStack(spacing: 0) {
                Rule()

                HStack {
                    Text("New-listing alerts").font(.prose(15))
                    Spacer()
                    AbodeSwitch(isOn: $listingAlerts)
                }
                .padding(.vertical, 8)
                Rule()

                NavigationLink(value: ProfileRoute.notifications) {
                    NavigationRow(title: "Notifications")
                }
                .buttonStyle(.plain)

                NavigationLink(value: ProfileRoute.help) {
                    NavigationRow(title: "Help & contact")
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Resolves a ProfileRoute to its screen. Each branch is erased to `AnyView`
/// so this view's type is uniform: a `switch` returning four different heavy
/// screen types builds a deep `_ConditionalContent`, whose generic metadata
/// overflows SkipFuse's instantiation on Android.
struct ProfileDestination: View {
    var route: ProfileRoute

    var body: some View {
        switch route {
        case .renterProfile: AnyView(RenterProfileView())
        case .affordability: AnyView(AffordabilityView())
        case .notifications: AnyView(NotificationsView())
        case .help: AnyView(HelpView())
        }
    }
}

/// A settings row: label, optional muted or gold suffix, chevron, hairline.
struct NavigationRow: View {
    var title: String
    var trailingNote: String?
    var noteIsAccent: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Text(title).font(.prose(15)).foregroundStyle(DS.Colors.text)
                if let trailingNote {
                    Text(" \(trailingNote)")
                        .font(.prose(15))
                        .foregroundStyle(noteIsAccent ? DS.Colors.accent : DS.Colors.ink(0.45))
                }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(DS.Colors.ink(0.35))
            }
            .padding(.vertical, 14)


            Rule()
        }
    }
}

/// A pushed sub-screen in the system's voice: back chevron, gold kicker,
/// display title, scrolling content.
///
/// The back button is an inline row, not a `.toolbar` item. On Android a
/// `.toolbar`/`.navigationBarBackButtonHidden` combination left the whole
/// screen blank; an explicit header renders reliably on both platforms.
struct SubScreen<Content: View>: View {
    @Environment(\.dismiss) var dismiss
    var kicker: String
    var title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(DS.Colors.text)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 8)

                Kicker(kicker)
                Text(title)
                    .font(.serifDisplay(30))
                    .foregroundStyle(DS.Colors.text)
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .padding(.bottom, 8)

            ScrollView {
                content
                    .padding(.horizontal, 22)
                    .padding(.top, 14)
                    .padding(.bottom, 30)
            }
        }
        .background(DS.Colors.bg, ignoresSafeAreaEdges: .top)
        .hideNavigationBar()
    }
}

