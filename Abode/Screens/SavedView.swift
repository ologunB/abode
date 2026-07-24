import SwiftUI

/// 1g — Saved: homes and searches.
struct SavedView: View {
    @Environment(AppState.self) private var state

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        @Bindable var state = state

        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Saved")
                    .font(.serifDisplay(33))
                    .foregroundStyle(DS.Colors.text)
                Text("\(state.savedListings.count) homes · \(state.savedSearches.count) searches")
                    .font(.prose(12.5))
                    .foregroundStyle(DS.Colors.ink(0.55))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 10)

            SegmentedControl(
                options: [(SavedSegment.homes, "Homes"), (SavedSegment.searches, "Searches")],
                selection: $state.savedSegment
            )
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 12)

            ScrollView {
                switch state.savedSegment {
                case .homes: homesGrid
                case .searches: searchesList
                }
            }
        }
        .background(DS.Colors.bg)
        .navigationBarHidden(true)
        .navigationDestination(for: Listing.self) { ListingDetailView(listing: $0) }
    }

    @ViewBuilder
    private var homesGrid: some View {
        if state.savedListings.isEmpty {
            EmptyState(
                title: "Nothing saved yet",
                message: "Tap the heart on a listing and it will keep here.",
                actionTitle: "Browse rentals"
            ) {
                state.selectedTab = .home
            }
            .padding(.top, 60)
        } else {
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(state.savedListings) { listing in
                    NavigationLink(value: listing) {
                        SavedCard(listing: listing)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 16)
        }
    }

    private var searchesList: some View {
        VStack(spacing: 0) {
            ForEach(state.savedSearches) { search in
                Button {
                    state.apply(search)
                } label: {
                    VStack(spacing: 0) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(search.name)
                                    .font(.proseSemibold(15))
                                    .foregroundStyle(DS.Colors.text)
                                Text(search.detail)
                                    .font(.prose(12))
                                    .foregroundStyle(DS.Colors.ink(0.6))
                            }
                            Spacer()
                            Text("\(search.newCount) new")
                                .font(.prose(11))
                                .foregroundStyle(DS.Colors.accent)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(DS.Colors.ink(0.35))
                        }
                        .padding(.vertical, 14)
                        .contentShape(Rectangle())

                        Rule()
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }
}

private struct SavedCard: View {
    var listing: Listing

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ListingPlate(gradient: listing.gradient)
                .frame(height: 110)
                .overlay(alignment: .topTrailing) {
                    SaveHeartButton(listing: listing, size: 15)
                        .padding(3)
                }

            Text(listing.name)
                .font(.proseSemibold(15))
                .foregroundStyle(DS.Colors.text)
                .lineLimit(1)
                .padding(.top, 6)

            PriceLabel(amount: listing.price, size: 14, showsPerMonth: true, perMonthSize: 11)

            Text(listing.neighbourhood)
                .font(.prose(11))
                .foregroundStyle(DS.Colors.ink(0.55))
        }
    }
}

/// Shared empty state, in the system's voice.
struct EmptyState: View {
    var title: String
    var message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: DS.Space.s2) {
            Text(title)
                .font(.serifDisplay(24))
                .foregroundStyle(DS.Colors.text)
            Text(message)
                .font(.prose(13))
                .foregroundStyle(DS.Colors.ink(0.6))
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                AbodeButton(title: actionTitle, style: .primary, action: action)
                    .padding(.top, DS.Space.s2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 40)
    }
}

#Preview {
    NavigationStack { SavedView() }.environment(AppState())
}
