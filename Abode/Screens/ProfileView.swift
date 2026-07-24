import SwiftUI

enum ProfileRoute: Hashable {
    case renterProfile, affordability, notifications, help
}

/// 1j — Profile: the account.
struct ProfileView: View {
    @Environment(AppState.self) private var state
    @State private var listingAlerts = true
    @State private var confirmingSignOut = false

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Kicker("Account")
                        .padding(.top, 6)
                        .padding(.bottom, 4)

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
                            NavigationRow(
                                title: "Saved searches",
                                trailingNote: "· \(state.savedSearches.count)"
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            state.selectedTab = .tours
                        } label: {
                            NavigationRow(
                                title: "Tour requests",
                                trailingNote: pendingNote,
                                noteIsAccent: true
                            )
                        }
                        .buttonStyle(.plain)

                        // Not in the design: the affordability screen (1i) is
                        // drawn but never given an entry point, so it hangs here.
                        NavigationLink(value: ProfileRoute.affordability) {
                            NavigationRow(title: "What you can carry")
                        }
                        .buttonStyle(.plain)
                    }

                    Kicker("Preferences")
                        .padding(.top, 20)
                        .padding(.bottom, 4)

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
        .background(DS.Colors.bg)
        .navigationBarHidden(true)
        .navigationDestination(for: ProfileRoute.self) { route in
            switch route {
            case .renterProfile: RenterProfileView()
            case .affordability: AffordabilityView()
            case .notifications: NotificationsView()
            case .help: HelpView()
            }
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
            .contentShape(Rectangle())

            Rule()
        }
    }
}

/// A pushed sub-screen in the system's voice: gold kicker, display title, back.
struct SubScreen<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    var kicker: String
    var title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Kicker(kicker)
                Text(title)
                    .font(.serifDisplay(30))
                    .foregroundStyle(DS.Colors.text)
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.bottom, 8)

            ScrollView {
                content
                    .padding(.horizontal, 22)
                    .padding(.top, 14)
                    .padding(.bottom, 30)
            }
        }
        .background(DS.Colors.bg)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(DS.Colors.text)
                }
            }
        }
    }
}

#Preview {
    NavigationStack { ProfileView() }.environment(AppState())
}
