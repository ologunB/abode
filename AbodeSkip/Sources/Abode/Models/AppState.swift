import SwiftUI

enum AbodeTab: Hashable {
    case home, search, saved, tours, you
}

enum TourKind: Hashable {
    case inPerson, video
}

enum SearchLayout: Hashable {
    case list, map
}

enum SavedSegment: Hashable {
    case homes, searches
}

enum IntentKind: Hashable, CaseIterable {
    case rent, sublet, roommate

    var label: String {
        switch self {
        case .rent: "To rent"
        case .sublet: "Sublet"
        case .roommate: "Roommate"
        }
    }
}

enum BedroomFilter: Hashable, CaseIterable {
    case studio, one, two, threePlus

    var label: String {
        switch self {
        case .studio: "Studio"
        case .one: "1"
        case .two: "2"
        case .threePlus: "3+"
        }
    }

    func matches(_ listing: Listing) -> Bool {
        switch self {
        case .studio: listing.beds == nil
        case .one: listing.beds == 1
        case .two: listing.beds == 2
        case .threePlus: (listing.beds ?? 0) >= 3
        }
    }
}

@Observable
@MainActor
final class AppState {

    // MARK: Session

    var hasOnboarded = false
    var intent: IntentKind = .rent
    var selectedTab: AbodeTab = .home

    var accountName = SampleData.renterFullName
    var accountEmail = SampleData.renterEmail

    /// Used for greetings.
    var firstName: String {
        accountName.split(separator: " ").first.map(String.init) ?? accountName
    }

    // MARK: Saved

    var savedListingIDs: Set<UUID> = Set(SampleData.saved.map(\.id))
    var savedSearches: [SavedSearch] = SampleData.savedSearches
    var savedSegment: SavedSegment = .homes

    // MARK: Search & filters

    var searchQuery = ""
    var searchLayout: SearchLayout = .map
    /// Which pin the map has focused, so the results sheet can lead with it.
    var focusedListingID: UUID?

    var minRent = 2_500
    var maxRent = 4_500
    /// Optional: tapping the active option clears it back to "any".
    var bedrooms: BedroomFilter? = .one
    var amenities: Set<String> = ["Laundry", "Pet-friendly"]
    var moveInBy = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 1)) ?? .now

    // MARK: Tours

    var tourRequests: [TourRequest] = []

    // MARK: Transient UI

    var toast: String?
    private var toastTask: Task<Void, Never>?

    // MARK: Derived

    var listings: [Listing] { SampleData.all }

    var savedListings: [Listing] {
        listings.filter { savedListingIDs.contains($0.id) }
    }

    /// Search results. The Home feed is deliberately *not* filtered — it is an
    /// editorial selection, and the design shows it unaffected by the refine
    /// sheet. Filters apply here and to the sheet's own count.
    var filteredListings: [Listing] {
        let query = searchQuery.trimmingCharacters(in: .whitespaces).lowercased()

        return listings.filter { listing in
            guard listing.price >= minRent, listing.price <= maxRent else { return false }

            if let bedrooms, !bedrooms.matches(listing) { return false }

            if !amenities.isEmpty, amenities.isDisjoint(with: listing.amenityTags) {
                return false
            }

            if !query.isEmpty {
                let haystack = [
                    listing.name, listing.neighbourhood, listing.address,
                ].joined(separator: " ").lowercased()
                if !haystack.contains(query) { return false }
            }

            return true
        }
    }

    /// Results with the focused pin promoted to the top.
    var resultsForSheet: [Listing] {
        let results = filteredListings
        guard let focusedListingID,
              let index = results.firstIndex(where: { $0.id == focusedListingID })
        else { return results }

        var reordered = results
        let focused = reordered.remove(at: index)
        reordered.insert(focused, at: 0)
        return reordered
    }

    var pendingTours: [TourRequest] {
        tourRequests.filter { $0.status != .cancelled }
    }

    // MARK: Actions

    func isSaved(_ listing: Listing) -> Bool {
        savedListingIDs.contains(listing.id)
    }

    func toggleSaved(_ listing: Listing) {
        if savedListingIDs.contains(listing.id) {
            savedListingIDs.remove(listing.id)
            showToast("Removed from saved")
        } else {
            savedListingIDs.insert(listing.id)
            showToast("Saved \(listing.name)")
        }
    }

    func resetFilters() {
        minRent = 2_500
        maxRent = 4_500
        bedrooms = nil
        amenities = []
        searchQuery = ""
    }

    /// Loads a saved search into the live filters and shows the results.
    func apply(_ search: SavedSearch) {
        searchQuery = search.query
        minRent = search.minRent
        maxRent = search.maxRent
        bedrooms = search.bedrooms
        amenities = search.amenities
        focusedListingID = nil
        selectedTab = .search
        showToast("Showing \(search.name)")
    }

    /// Jumps to Search with a single filter pre-applied, from a Home chip.
    func search(neighbourhood: String) {
        resetFilters()
        searchQuery = neighbourhood
        selectedTab = .search
    }

    func requestTour(
        listing: Listing,
        kind: TourKind,
        weekday: String,
        dayNumber: Int,
        time: String,
        note: String
    ) {
        tourRequests.append(
            TourRequest(
                listingID: listing.id,
                listingName: listing.name,
                gradient: listing.gradient,
                kind: kind,
                weekday: weekday,
                dayNumber: dayNumber,
                time: time,
                note: note
            )
        )
        showToast("Tour requested — \(weekday) \(dayNumber) at \(time)")
    }

    func cancelTour(_ request: TourRequest) {
        guard let index = tourRequests.firstIndex(where: { $0.id == request.id }) else { return }
        tourRequests[index].status = .cancelled
        showToast("Tour request withdrawn")
    }

    func listing(withID id: UUID) -> Listing? {
        listings.first { $0.id == id }
    }

    /// Entering the app always lands on Home — signing out from the profile
    /// tab and back in should not drop you back on the profile.
    func signIn(name: String?, email: String) {
        if let name, !name.isEmpty { accountName = name }
        accountEmail = email
        selectedTab = .home
        hasOnboarded = true
    }

    func signOut() {
        hasOnboarded = false
        selectedTab = .home
        savedSegment = .homes
        focusedListingID = nil
        searchQuery = ""
        toast = nil
    }

    func showToast(_ message: String) {
        toast = message
        toastTask?.cancel()
        toastTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { self?.toast = nil }
        }
    }
}
