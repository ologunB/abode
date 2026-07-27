import SwiftUI

struct Listing: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var price: Int
    /// `nil` reads as "Studio".
    var beds: Int?
    var baths: Int
    var sqft: Int?
    var yearBuilt: Int?
    var neighbourhood: String
    /// The long form used on the detail screen.
    var address: String
    var summary: String
    var amenities: [String]
    /// Normalised keys matching the refine sheet's vocabulary. The display
    /// amenities are prose ("In-unit laundry"), so filtering needs its own set.
    var amenityTags: Set<String> = []
    var badges: [String]
    /// The gold one-liner under a row — "Available Aug 1", "No fee".
    var note: String?
    var availability: String
    var leaseTerm: String
    var photoCount: Int
    var gradient: PlateGradient
    var isEditorsPick: Bool = false

    var bedsLabel: String {
        guard let beds else { return "Studio" }
        return "\(beds) bed"
    }

    var bedsValue: String {
        guard let beds else { return "0" }
        return "\(beds)"
    }

    /// "2 bed · 1 bath · 940 sqft"
    var specLine: String {
        var parts = [bedsLabel, "\(baths) bath"]
        if let sqft { parts.append("\(sqft) sqft") }
        return parts.joined(separator: " · ")
    }
}

struct LeasingAgent: Hashable {
    var name: String
    var firstName: String
    var company: String
    var rating: Double
    var responseTime: String
    var gradient: PlateGradient
}

/// A stored search. Carries the filter payload so tapping the row re-runs it.
struct SavedSearch: Identifiable, Hashable {
    var id = UUID()
    var name: String
    var detail: String
    var newCount: Int
    var query: String = ""
    var minRent: Int = 1_500
    var maxRent: Int = 7_000
    var bedrooms: BedroomFilter?
    var amenities: Set<String> = []
}
