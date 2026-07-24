import SwiftUI

/// 1e — Listing detail: the plate and the facts.
struct ListingDetailView: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    var listing: Listing
    @State private var showingGallery = false
    @State private var isExpanded = false
    @State private var photoIndex = 0

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero
                    facts
                }
            }
            .ignoresSafeArea(edges: .top)

            bottomBar
        }
        .background(DS.Colors.bg)
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showingGallery) {
            GalleryView(listing: listing, index: $photoIndex)
        }
        .navigationDestination(for: DetailRoute.self) { route in
            switch route {
            case .tour: ScheduleTourView(listing: listing)
            }
        }
    }

    enum DetailRoute: Hashable { case tour }

    private var hero: some View {
        PlateImage(gradient: listing.gradient, motif: .archHero)
            .frame(height: 320)
            .overlay(alignment: .bottom) {
                Rectangle().fill(DS.Colors.surface).frame(height: 6)
            }
            .overlay(alignment: .top) {
                HStack {
                    FloatingCircleButton(systemImage: "chevron.left") { dismiss() }
                    Spacer()
                    HStack(spacing: 8) {
                        ShareLink(
                            item: shareText,
                            subject: Text(listing.name),
                            message: Text("Found this on Abode")
                        ) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(DS.Colors.text)
                                .frame(width: 38, height: 38)
                                .background(DS.Colors.bg.opacity(0.85), in: Circle())
                        }
                        .buttonStyle(.plain)

                        FloatingCircleButton(
                            systemImage: state.isSaved(listing) ? "heart.fill" : "heart",
                            tint: DS.Colors.accent
                        ) {
                            state.toggleSaved(listing)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 62)
            }
            .overlay(alignment: .bottomTrailing) {
                Text("\(photoIndex + 1) / \(listing.photoCount)")
                    .font(.prose(11))
                    .tracking(0.44)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(DS.Colors.text.opacity(0.6), in: Capsule())
                    .padding(.trailing, 14)
                    .padding(.bottom, 18)
            }
            .contentShape(Rectangle())
            .onTapGesture { showingGallery = true }
    }

    private var shareText: String {
        "\(listing.name) — \(listing.price.usd)/mo, \(listing.specLine), \(listing.address)"
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                ForEach(Array(listing.badges.enumerated()), id: \.offset) { index, badge in
                    Tag(text: badge, style: index == 0 ? .outline : .neutral)
                }
            }
            .padding(.bottom, 10)

            HStack(alignment: .firstTextBaseline) {
                Text(listing.name)
                    .font(.serifDisplay(32))
                    .foregroundStyle(DS.Colors.text)
                Spacer()
                PriceLabel(amount: listing.price, size: 24)
            }

            Text(listing.address)
                .font(.prose(13))
                .foregroundStyle(DS.Colors.ink(0.6))
                .padding(.top, 3)

            Rule().padding(.vertical, 16)

            HStack(spacing: 0) {
                StatColumn(value: listing.bedsValue, label: "Beds")
                statDivider
                StatColumn(value: "\(listing.baths)", label: "Bath")
                statDivider
                StatColumn(value: listing.sqft.map(String.init) ?? "—", label: "Sqft")
                statDivider
                StatColumn(value: listing.yearBuilt.map(String.init) ?? "—", label: "Built")
            }

            Rule().padding(.vertical, 16)

            JustifiedText(text: listing.summary, lineLimit: isExpanded ? 0 : 4)
                .padding(.bottom, 8)

            Button(isExpanded ? "Read less" : "Read more") {
                withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() }
            }
            .font(.prose(12))
            .foregroundStyle(DS.Colors.accent)
            .padding(.bottom, 16)

            Kicker("In the apartment").padding(.bottom, 10)

            FlowLayout(spacing: 8) {
                ForEach(listing.amenities, id: \.self) { amenity in
                    Tag(text: amenity)
                }
            }
            .padding(.bottom, 18)

            agentCard.padding(.bottom, 18)

            neighbourhoodMap

            Text("\(listing.neighbourhood) · walkable, tree-lined")
                .font(.prose(11))
                .foregroundStyle(DS.Colors.ink(0.5))
                .padding(.top, 6)
        }
        .padding(.horizontal, 22)
        .padding(.top, 20)
        .padding(.bottom, 90)
    }

    private var agentCard: some View {
        AgentCard(agent: SampleData.agent)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(DS.Colors.divider)
            .frame(width: 1, height: 34)
    }

    private var neighbourhoodMap: some View {
        Button {
            state.searchQuery = listing.neighbourhood
            state.searchLayout = .map
            state.focusedListingID = listing.id
            state.selectedTab = .search
        } label: {
            Plate(cornerRadius: 5) {
                MapBackdrop()
                    .overlay {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(DS.Colors.accent)
                    }
            }
            .frame(height: 120)
        }
        .buttonStyle(.plain)
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Available")
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.ink(0.5))
                Text("\(listing.availability) · \(listing.leaseTerm)")
                    .font(.serifDisplay(16))
                    .foregroundStyle(DS.Colors.text)
            }
            Spacer()
            NavigationLink(value: DetailRoute.tour) {
                Text("Schedule a tour")
                    .font(.serifHeading(14))
                    .foregroundStyle(DS.Colors.accent)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 11)
                    .overlay {
                        RoundedRectangle(cornerRadius: DS.Radius.md)
                            .stroke(DS.Colors.accent, lineWidth: 1)
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .background(DS.Colors.bg)
        .overlay(alignment: .top) { Rule() }
    }
}

/// The leasing-agent row, shared by the detail and tour screens.
struct AgentCard: View {
    @Environment(\.openURL) private var openURL
    var agent: LeasingAgent

    var body: some View {
        HStack(spacing: 14) {
            Plate(cornerRadius: 28, matWidth: 3) {
                PlateImage(gradient: agent.gradient)
            }
            .frame(width: 56, height: 56)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 0) {
                Text(agent.name)
                    .font(.serifDisplay(19))
                    .foregroundStyle(DS.Colors.text)
                Text("Leasing agent · \(agent.company)")
                    .font(.prose(12))
                    .foregroundStyle(DS.Colors.ink(0.6))
                    .fixedSize(horizontal: false, vertical: true)
                Text("★ \(agent.rating, specifier: "%.1f") · \(agent.responseTime)")
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 3)
            }

            Spacer(minLength: 4)

            VStack(spacing: 8) {
                AbodeIconButton(systemImage: "phone") {
                    if let url = URL(string: "tel://15550100") { openURL(url) }
                }
                AbodeIconButton(systemImage: "bubble.left") {
                    if let url = URL(string: "sms://15550100") { openURL(url) }
                }
            }
        }
        .padding(DS.Space.s3)
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.md).stroke(DS.Colors.divider, lineWidth: 1)
        }
        .elevationSM()
    }
}

#Preview {
    NavigationStack {
        ListingDetailView(listing: SampleData.alderman)
    }
    .environment(AppState())
}
