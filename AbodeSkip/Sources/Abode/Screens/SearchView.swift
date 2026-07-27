import SwiftUI

/// The stylised street grid behind the search map. Coordinates are transcribed
/// from the design's SVG (a 402 × 460 viewBox) and scaled to fit.
///
/// Shapes rather than `Canvas`: SkipSwiftUI has no `Canvas`, but `Shape`/`Path`
/// stroking is fully supported and renders identically on both platforms.
struct MapBackdrop: View {
    static let box = CGSize(width: 402, height: 460)

    var body: some View {
        GeometryReader { geo in
            let sx = geo.size.width / Self.box.width
            let sy = geo.size.height / Self.box.height
            ZStack {
                Color(hex: 0xE9_E6_DF)
                // The park block.
                Rectangle()
                    .fill(Color(hex: 0xDE_D9_CE, opacity: 0.6))
                    .frame(width: 70 * sx, height: 60 * sy)
                    .position(x: (150 + 35) * sx, y: (120 + 30) * sy)
                MapThoroughfares()
                    .stroke(Color(hex: 0xCF_CA_BF),
                            style: StrokeStyle(lineWidth: 8 * sx, lineCap: .round))
                MapLanes()
                    .stroke(Color(hex: 0xDC_D8_CE), lineWidth: 3 * sx)
            }
        }
        .clipped()
    }
}

/// The five main streets, in the 402×460 design space.
struct MapThoroughfares: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / MapBackdrop.box.width
        let sy = rect.height / MapBackdrop.box.height
        func line(_ p: inout Path, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) {
            p.move(to: CGPoint(x: x0 * sx, y: y0 * sy))
            p.addLine(to: CGPoint(x: x1 * sx, y: y1 * sy))
        }
        var p = Path()
        line(&p, -20, 90, 440, 140)
        line(&p, -20, 250, 440, 210)
        line(&p, 60, -20, 120, 480)
        line(&p, 240, -20, 300, 480)
        line(&p, -20, 360, 440, 400)
        return p
    }
}

/// The two thinner lanes.
struct MapLanes: Shape {
    func path(in rect: CGRect) -> Path {
        let sx = rect.width / MapBackdrop.box.width
        let sy = rect.height / MapBackdrop.box.height
        var p = Path()
        p.move(to: CGPoint(x: -20 * sx, y: 170 * sy))
        p.addLine(to: CGPoint(x: 440 * sx, y: 175 * sy))
        p.move(to: CGPoint(x: 170 * sx, y: -20 * sy))
        p.addLine(to: CGPoint(x: 200 * sx, y: 480 * sy))
        return p
    }
}

/// A price pin. The focused pin fills with gold.
struct MapPin: View {
    var amount: Int
    var isFocused: Bool

    var body: some View {
        Text(amount.usd)
            .font(.serifDisplay(13))

            .foregroundStyle(isFocused ? .white : DS.Colors.accent800)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(isFocused ? DS.Colors.accent : DS.Colors.bg, in: Capsule())
            .overlay {
                if !isFocused {
                    Capsule().stroke(DS.Colors.accent, lineWidth: 1)
                }
            }
            .shadow(
                color: isFocused ? DS.Shadow.mdColor : DS.Shadow.smColor,
                radius: isFocused ? DS.Shadow.mdRadius : DS.Shadow.smRadius,
                y: isFocused ? DS.Shadow.mdY : DS.Shadow.smY
            )
            .scaleEffect(isFocused ? 1.06 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.75), value: isFocused)
    }
}

/// 1c — Search: map and results.
struct SearchView: View {
    @Environment(AppState.self) var state
    @FocusState var queryFocused: Bool
    @State var showingFilters = false

    /// Fixed pin placements, so a listing keeps its spot on the map.
    private static let placements: [CGPoint] = [
        CGPoint(x: 0.36, y: 0.26),
        CGPoint(x: 0.63, y: 0.45),
        CGPoint(x: 0.68, y: 0.16),
        CGPoint(x: 0.28, y: 0.60),
        CGPoint(x: 0.52, y: 0.72),
        CGPoint(x: 0.80, y: 0.62),
    ]

    private func placement(for listing: Listing) -> CGPoint {
        guard let index = state.listings.firstIndex(where: { $0.id == listing.id }) else {
            return CGPoint(x: 0.5, y: 0.5)
        }
        return Self.placements[index % Self.placements.count]
    }

    var body: some View {
        @Bindable var state = state

        VStack(spacing: 0) {
            searchBar

            if state.searchLayout == .map {
                mapPane
            } else {
                listPane
            }

            resultsSheet
        }
        .background(DS.Colors.bg, ignoresSafeAreaEdges: .top)
        .hideNavigationBar()
        .navigationDestination(for: Listing.self) { ListingDetailView(listing: $0) }
        .sheet(isPresented: $showingFilters) { FilterSheet() }

    }

    private var searchBar: some View {
        @Bindable var state = state

        return HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .light))
                    .foregroundStyle(DS.Colors.accent)

                TextField("Where to, \(state.firstName)?", text: $state.searchQuery)
                    .font(.prose(14))
                    .foregroundStyle(DS.Colors.ink(0.85))
                    .tint(DS.Colors.accent)
                    .focused($queryFocused)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
                    .compactField()

                if !state.searchQuery.isEmpty {
                    Button {
                        state.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14))
                            .foregroundStyle(DS.Colors.ink(0.3))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .overlay {
                RoundedRectangle(cornerRadius: DS.Radius.md)
                    .stroke(queryFocused ? DS.Colors.accent : DS.Colors.divider, lineWidth: 1)
            }

            AbodeIconButton(systemImage: "line.3.horizontal") {
                queryFocused = false
                showingFilters = true
            }
            .overlay(alignment: .topTrailing) {
                if activeFilterCount > 0 {
                    Circle()
                        .fill(DS.Colors.accent)
                        .frame(width: 7, height: 7)
                        .offset(x: 3, y: -3)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
        .padding(.bottom, 12)
        .background(DS.Colors.bg, ignoresSafeAreaEdges: .top)
    }

    private var activeFilterCount: Int {
        var count = state.amenities.count
        if state.bedrooms != nil { count += 1 }
        if state.minRent != 2_500 || state.maxRent != 4_500 { count += 1 }
        return count
    }

    private var layoutToggle: some View {
        @Bindable var state = state
        return SegmentedControl(
            options: [(SearchLayout.list, "List"), (SearchLayout.map, "Map")],
            selection: $state.searchLayout,
            fillsWidth: false
        )
    }

    private var mapPane: some View {
        GeometryReader { geometry in
            MapBackdrop()
                .overlay {
                    ForEach(state.filteredListings) { listing in
                        let spot = placement(for: listing)
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.focusedListingID =
                                    state.focusedListingID == listing.id ? nil : listing.id
                            }
                        } label: {
                            MapPin(
                                amount: listing.price,
                                isFocused: state.focusedListingID == listing.id
                            )
                        }
                        .buttonStyle(.plain)
                        .position(
                            x: spot.x * geometry.size.width,
                            y: spot.y * geometry.size.height
                        )
                    }
                }
                .overlay(alignment: .top) {
                    layoutToggle
                        .background(DS.Colors.bg, in: RoundedRectangle(cornerRadius: DS.Radius.md))
                        .elevationSM()
                        .padding(.top, 14)
                }

                .onTapGesture { state.focusedListingID = nil }
        }
        .clipped()
    }

    private var listPane: some View {
        ScrollView {
            VStack(spacing: 16) {
                layoutToggle.padding(.top, 4)

                if state.filteredListings.isEmpty {
                    emptyResults.padding(.top, 40)
                } else {
                    ForEach(state.filteredListings) { listing in
                        NavigationLink(value: listing) {
                            ListingRow(listing: listing)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
    }

    private var emptyResults: some View {
        VStack(spacing: DS.Space.s3) {
            Text("Nothing matches")
                .font(.serifDisplay(24))
                .foregroundStyle(DS.Colors.text)
            Text("Widen the rent range or clear a filter or two.")
                .font(.prose(13))
                .foregroundStyle(DS.Colors.ink(0.6))
                .multilineTextAlignment(.center)
            AbodeButton(title: "Clear filters", style: .primary) {
                state.resetFilters()
            }
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
    }

    private var resultsSheet: some View {
        VStack(spacing: 0) {
            SheetGrabber().padding(.bottom, 12)

            HStack(alignment: .firstTextBaseline) {
                Text("\(state.filteredListings.count) rental\(state.filteredListings.count == 1 ? "" : "s")")
                    .font(.serifDisplay(18))
                    .foregroundStyle(DS.Colors.text)
                Spacer()
                Text("Sort: Newest")
                    .font(.prose(11))
                    .tracking(0.44)
                    .foregroundStyle(DS.Colors.accent)
            }
            .padding(.bottom, 12)

            if state.filteredListings.isEmpty {
                Text("No rentals match these filters.")
                    .font(.prose(13))
                    .foregroundStyle(DS.Colors.ink(0.55))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 8)
            } else {
                VStack(spacing: 14) {
                    ForEach(state.resultsForSheet.prefix(2)) { listing in
                        NavigationLink(value: listing) {
                            ListingRow(listing: listing, plateSize: CGSize(width: 84, height: 66))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14)
                .fill(DS.Colors.bg)
                .shadow(color: Color(hex: 0x2D_2B_2B, opacity: 0.08), radius: 10, y: -6)
        }
        .overlay(alignment: .top) { Rule() }
    }
}

