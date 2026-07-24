import SwiftUI

/// The stylised street grid behind the search map. Coordinates are transcribed
/// from the design's SVG (a 402 × 460 viewBox) and scaled to fit.
struct MapBackdrop: View {
    private static let box = CGSize(width: 402, height: 460)

    private static let thoroughfares: [(CGPoint, CGPoint)] = [
        (CGPoint(x: -20, y: 90), CGPoint(x: 440, y: 140)),
        (CGPoint(x: -20, y: 250), CGPoint(x: 440, y: 210)),
        (CGPoint(x: 60, y: -20), CGPoint(x: 120, y: 480)),
        (CGPoint(x: 240, y: -20), CGPoint(x: 300, y: 480)),
        (CGPoint(x: -20, y: 360), CGPoint(x: 440, y: 400)),
    ]

    private static let lanes: [(CGPoint, CGPoint)] = [
        (CGPoint(x: -20, y: 170), CGPoint(x: 440, y: 175)),
        (CGPoint(x: 170, y: -20), CGPoint(x: 200, y: 480)),
    ]

    var body: some View {
        Canvas { context, size in
            let sx = size.width / Self.box.width
            let sy = size.height / Self.box.height
            func map(_ point: CGPoint) -> CGPoint {
                CGPoint(x: point.x * sx, y: point.y * sy)
            }

            // The park block.
            context.fill(
                Path(CGRect(x: 150 * sx, y: 120 * sy, width: 70 * sx, height: 60 * sy)),
                with: .color(Color(hex: 0xDE_D9_CE, opacity: 0.6))
            )

            for (start, end) in Self.thoroughfares {
                var path = Path()
                path.move(to: map(start))
                path.addLine(to: map(end))
                context.stroke(
                    path,
                    with: .color(Color(hex: 0xCF_CA_BF)),
                    style: StrokeStyle(lineWidth: 8 * sx, lineCap: .round)
                )
            }

            for (start, end) in Self.lanes {
                var path = Path()
                path.move(to: map(start))
                path.addLine(to: map(end))
                context.stroke(path, with: .color(Color(hex: 0xDC_D8_CE)), lineWidth: 3 * sx)
            }
        }
        .background(Color(hex: 0xE9_E6_DF))
    }
}

/// A price pin. The focused pin fills with gold.
struct MapPin: View {
    var amount: Int
    var isFocused: Bool

    var body: some View {
        Text(amount.usd)
            .font(.serifDisplay(13))
            .monospacedDigit()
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
    @Environment(AppState.self) private var state
    @FocusState private var queryFocused: Bool
    @State private var showingFilters = false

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
        .background(DS.Colors.bg)
        .navigationBarHidden(true)
        .navigationDestination(for: Listing.self) { ListingDetailView(listing: $0) }
        .sheet(isPresented: $showingFilters) { FilterSheet() }
        .onAppear {
            #if DEBUG
            if DebugScreen.focusesField { queryFocused = true }
            #endif
        }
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

                if !state.searchQuery.isEmpty {
                    Button {
                        state.searchQuery = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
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

            AbodeIconButton(systemImage: "line.3.horizontal.decrease") {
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
        .background(DS.Colors.bg)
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
                .contentShape(Rectangle())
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

#Preview {
    NavigationStack { SearchView() }.environment(AppState())
}
