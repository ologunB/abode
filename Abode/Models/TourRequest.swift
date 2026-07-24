import SwiftUI

struct TourRequest: Identifiable, Hashable {
    enum Status: String {
        case pending = "Pending"
        case confirmed = "Confirmed"
        case cancelled = "Cancelled"
    }

    var id = UUID()
    var listingID: UUID
    var listingName: String
    var gradient: PlateGradient
    var kind: TourKind
    var weekday: String
    var dayNumber: Int
    var time: String
    var note: String = ""
    var status: Status = .pending

    var kindLabel: String {
        kind == .inPerson ? "in person" : "video call"
    }

    /// "Fri 25 at 11:30 · in person"
    var summary: String {
        "\(weekday) \(dayNumber) at \(time) · \(kindLabel)"
    }
}
