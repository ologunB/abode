import SwiftUI

/// 1b — Home, the discovery feed.
///
/// Deliberately unfiltered: this is an editorial selection, and in the design
/// it is unaffected by the refine sheet. Filters live on Search.
struct HomeView: View {
    @Environment(AppState.self) private var state

    private var featured: Listing { SampleData.alderman }
    private var nearby: [Listing] {
        state.listings.filter { $0.id != featured.id }
    }

    private let chips = ["Cobble Hill", "$3–4k", "2 bed", "Pet-friendly"]

    var body: some View {
        VStack(spacing: 0) {
            header
            chipRow

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Kicker("Featured this week")
                        .padding(.top, 8)
                        .padding(.bottom, 10)

                    NavigationLink(value: featured) {
                        featuredCard
                    }
                    .buttonStyle(.plain)

                    Rule().padding(.vertical, 14)

                    Kicker("More near you")
                        .padding(.bottom, 12)

                    VStack(spacing: 16) {
                        ForEach(nearby) { listing in
                            NavigationLink(value: listing) {
                                ListingRow(listing: listing)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        state.resetFilters()
                        state.selectedTab = .search
                    } label: {
                        Tag(text: "See all \(state.listings.count) rentals", style: .outline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .background(DS.Colors.bg)
        .navigationBarHidden(true)
        .navigationDestination(for: Listing.self) { ListingDetailView(listing: $0) }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Wordmark(tracking: 4.5)
                Spacer()
                HStack(spacing: 16) {
                    Button {
                        state.searchLayout = .map
                        state.selectedTab = .search
                    } label: {
                        Image(systemName: "magnifyingglass")
                    }
                    Button {
                        state.searchLayout = .list
                        state.selectedTab = .search
                    } label: {
                        Image(systemName: "square.grid.2x2")
                    }
                }
                .buttonStyle(.plain)
                .font(.system(size: 18, weight: .light))
                .foregroundStyle(DS.Colors.accent)
            }
            .padding(.bottom, 8)

            Text("Good morning, \(state.firstName)")
                .font(.serifDisplay(33))
                .tracking(-0.66)
                .foregroundStyle(DS.Colors.text)

            Text("12 new listings in your searches")
                .font(.prose(12.5))
                .foregroundStyle(DS.Colors.ink(0.55))
                .padding(.top, 2)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 10)
        .background(DS.Colors.bg)
        .overlay(alignment: .bottom) { Rule() }
    }

    /// Each chip is a shortcut into Search with that filter applied.
    private var chipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(chips.enumerated()), id: \.offset) { index, chip in
                    Button {
                        apply(chip)
                    } label: {
                        Tag(text: chip, style: index == 0 ? .outline : .neutral)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    private func apply(_ chip: String) {
        state.resetFilters()
        switch chip {
        case "$3–4k":
            state.minRent = 3_000
            state.maxRent = 4_000
        case "2 bed":
            state.bedrooms = .two
        case "Pet-friendly":
            state.amenities = ["Pet-friendly"]
        default:
            state.searchQuery = chip
        }
        state.selectedTab = .search
    }

    private var featuredCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            ListingPlate(gradient: featured.gradient, motif: .archWide, cornerRadius: 5)
                .frame(height: 200)
                .overlay(alignment: .topTrailing) {
                    SaveHeartButton(listing: featured)
                        .padding(12)
                }
                .padding(.bottom, 10)

            HStack(alignment: .firstTextBaseline) {
                Text(featured.name)
                    .font(.serifHeading(22))
                    .foregroundStyle(DS.Colors.text)
                Spacer()
                PriceLabel(amount: featured.price, size: 19, showsPerMonth: true, perMonthSize: 12)
            }

            Text("\(featured.specLine) — \(featured.neighbourhood)")
                .font(.prose(12.5))
                .foregroundStyle(DS.Colors.ink(0.6))
                .padding(.top, 2)
        }
    }
}

/// The horizontal listing row used on Home, Search and Tours.
struct ListingRow: View {
    var listing: Listing
    var plateSize: CGSize = CGSize(width: 96, height: 78)

    private var specLine: String {
        var parts: [String] = [listing.bedsLabel, "\(listing.baths) bath", listing.neighbourhood]
        if plateSize.width < 90 { parts.remove(at: 1) }
        return parts.joined(separator: " · ")
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ListingPlate(gradient: listing.gradient)
                .frame(width: plateSize.width, height: plateSize.height)

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text(listing.name)
                        .font(.proseSemibold(17))
                        .foregroundStyle(DS.Colors.text)
                        .lineLimit(1)
                    Spacer(minLength: 8)
                    PriceLabel(amount: listing.price, size: 15)
                }

                Text(specLine)
                    .font(.prose(12))
                    .foregroundStyle(DS.Colors.ink(0.6))
                    .padding(.top, 3)

                if let note = listing.note {
                    Text(note)
                        .font(.prose(11))
                        .foregroundStyle(DS.Colors.accent)
                        .padding(.top, 6)
                }
            }
        }
        .contentShape(Rectangle())
    }
}

/// The heart, wherever it appears over a plate.
struct SaveHeartButton: View {
    @Environment(AppState.self) private var state
    var listing: Listing
    var size: CGFloat = 18

    var body: some View {
        Button {
            state.toggleSaved(listing)
        } label: {
            Image(systemName: state.isSaved(listing) ? "heart.fill" : "heart")
                .font(.system(size: size, weight: .light))
                .foregroundStyle(DS.Colors.accent)
                .padding(4)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack { HomeView() }.environment(AppState())
}
