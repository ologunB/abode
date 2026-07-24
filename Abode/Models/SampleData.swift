import SwiftUI

/// Every listing, agent and figure below is transcribed from the design file
/// rather than invented — the copy is part of the design.
enum SampleData {

    static let alderman = Listing(
        name: "The Alderman",
        price: 4_200,
        beds: 2,
        baths: 1,
        sqft: 940,
        yearBuilt: 1908,
        neighbourhood: "Carroll Gardens",
        address: "First Place, Carroll Gardens, Brooklyn",
        summary: """
            A parlour-floor two-bedroom in a restored 1908 brownstone, with the \
            original plaster mouldings, two south-facing bays and a working marble \
            mantel. The kitchen has been quietly updated; the second room takes a \
            garden view. Laundry in the building, and the F train a short walk down \
            Smith Street.
            """,
        amenities: ["Dishwasher", "In-unit laundry", "Hardwood", "Marble mantel", "Bay windows"],
        amenityTags: ["Laundry", "Dishwasher", "Pet-friendly"],
        badges: ["No broker fee", "Pet-friendly"],
        note: "Just listed",
        availability: "Aug 1",
        leaseTerm: "12-mo lease",
        photoCount: 18,
        gradient: PlateGradient([0xEF_E3_CB, 0xCB_B4_89, 0xA2_83_5A], midpoint: 0.55),
        isEditorsPick: true
    )

    static let sowden = Listing(
        name: "Sowden House",
        price: 2_650,
        beds: nil,
        baths: 1,
        sqft: 480,
        yearBuilt: 1921,
        neighbourhood: "Cobble Hill",
        address: "Strong Place, Cobble Hill, Brooklyn",
        summary: """
            A top-floor studio with a deep dormer window and the original pine \
            boards. Compact, quiet, and a short walk from Court Street.
            """,
        amenities: ["Hardwood", "Dormer window", "Heat included"],
        amenityTags: ["Laundry"],
        badges: ["No fee"],
        note: "Available Aug 1",
        availability: "Aug 1",
        leaseTerm: "12-mo lease",
        photoCount: 11,
        gradient: PlateGradient([0xE7_DA_BF, 0xC3_AB_7D])
    )

    static let linden = Listing(
        name: "Linden Terrace",
        price: 3_150,
        beds: 1,
        baths: 1,
        sqft: 680,
        yearBuilt: 1931,
        neighbourhood: "Prospect Hts",
        address: "Lincoln Place, Prospect Heights, Brooklyn",
        summary: """
            A one-bedroom on a tree-lined block, with a south-facing living room \
            and a renovated kitchen. Laundry in the building.
            """,
        amenities: ["Elevator", "Laundry", "Dishwasher"],
        amenityTags: ["Elevator", "Laundry", "Dishwasher", "Pet-friendly"],
        badges: ["Pet-friendly"],
        note: "Broker fee waived",
        availability: "Sep 1",
        leaseTerm: "12-mo lease",
        photoCount: 14,
        gradient: PlateGradient([0xE4_D3_B0, 0xB8_9A_68])
    )

    static let ferry = Listing(
        name: "Ferry Building Lofts",
        price: 3_900,
        beds: 1,
        baths: 1,
        sqft: 820,
        yearBuilt: 1896,
        neighbourhood: "Dumbo",
        address: "Water Street, Dumbo, Brooklyn",
        summary: """
            A converted warehouse loft with twelve-foot ceilings, cast-iron columns \
            and a bridge view from the north windows.
            """,
        amenities: ["High ceilings", "Elevator", "Doorman"],
        amenityTags: ["Elevator", "Doorman", "Pet-friendly"],
        badges: ["Pet-friendly"],
        note: nil,
        availability: "Aug 15",
        leaseTerm: "12-mo lease",
        photoCount: 9,
        gradient: PlateGradient([0xEC_E0_C6, 0xC6_AC_79])
    )

    static let hawthorne = Listing(
        name: "The Hawthorne",
        price: 4_450,
        beds: 2,
        baths: 2,
        sqft: 1_050,
        yearBuilt: 1912,
        neighbourhood: "Fort Greene",
        address: "South Portland Avenue, Fort Greene, Brooklyn",
        summary: """
            A full-floor two-bedroom facing the park, with bay windows at both ends \
            and a working fireplace in the front room.
            """,
        amenities: ["Fireplace", "Outdoor", "Dishwasher", "Hardwood"],
        amenityTags: ["Outdoor", "Dishwasher", "Parking"],
        badges: ["No broker fee"],
        note: nil,
        availability: "Sep 1",
        leaseTerm: "12-mo lease",
        photoCount: 16,
        gradient: PlateGradient([0xDD_CE_AC, 0xB3_98_67])
    )

    static let consulate = Listing(
        name: "The Consulate",
        price: 6_800,
        beds: 3,
        baths: 2,
        sqft: 1_540,
        yearBuilt: 1889,
        neighbourhood: "Brooklyn Heights",
        address: "Remsen Street, Brooklyn Heights, Brooklyn",
        summary: """
            A parlour-and-garden duplex in a landmarked row, with the original \
            staircase, four working fireplaces and a walled garden behind.
            """,
        amenities: ["Garden", "Fireplace", "Dishwasher", "Hardwood", "Laundry"],
        amenityTags: ["Outdoor", "Laundry", "Dishwasher", "Pet-friendly"],
        badges: ["Pet-friendly"],
        note: nil,
        availability: "Oct 1",
        leaseTerm: "12-mo lease",
        photoCount: 22,
        gradient: PlateGradient([0xE9_DC_C4, 0xC9_B1_84])
    )

    static let all: [Listing] = [alderman, sowden, linden, ferry, hawthorne, consulate]

    /// The four homes shown on the Saved grid.
    static let saved: [Listing] = [alderman, linden, ferry, hawthorne]

    static let agent = LeasingAgent(
        name: "Margaret Ovid",
        firstName: "Margaret",
        company: "Kestrel & Co.",
        rating: 4.9,
        responseTime: "responds within an hour",
        gradient: PlateGradient([0xE2_D3_AF, 0xB7_98_6A])
    )

    static let savedSearches: [SavedSearch] = [
        .init(
            name: "Cobble Hill · 2 bed", detail: "$3–4k · pet-friendly", newCount: 4,
            query: "Cobble Hill", minRent: 3_000, maxRent: 4_000,
            bedrooms: nil, amenities: ["Pet-friendly"]
        ),
        .init(
            name: "Carroll Gardens", detail: "$3.5–5k · no fee", newCount: 6,
            query: "Carroll Gardens", minRent: 3_500, maxRent: 5_000,
            bedrooms: nil, amenities: []
        ),
        .init(
            name: "Fort Greene · 1 bed", detail: "Under $3.5k", newCount: 2,
            query: "", minRent: 1_500, maxRent: 3_500,
            bedrooms: .one, amenities: []
        ),
    ]

    /// Gallery captions for the Alderman plates.
    static let galleryCaptions = [
        "The parlour, looking toward the bay windows",
        "The front room, morning light",
        "The kitchen, quietly updated",
        "The second bedroom, garden view",
        "The marble mantel, original to the house",
    ]

    static let galleryGradients: [PlateGradient] = [
        PlateGradient([0xE7_DA_BF, 0xC3_AB_7D]),
        PlateGradient([0xE4_D3_B0, 0xB8_9A_68]),
        PlateGradient([0xE9_DC_C4, 0xC9_B1_84]),
        PlateGradient([0xDD_CE_AC, 0xB3_98_67]),
        PlateGradient([0xEC_E0_C6, 0xC6_AC_79]),
    ]

    static let renterName = "Iris"
    static let renterFullName = "Iris Calloway"
    static let renterEmail = "iris.calloway@post.com"
}
