import SwiftUI

/// Not drawn in the design — the profile links to it. Built from the system's
/// own switch and rules.
struct NotificationsView: View {
    @State var newListings = true
    @State var priceDrops = true
    @State var tourUpdates = true
    @State var agentMessages = true
    @State var weeklyDigest = false
    @State var productNews = false

    var body: some View {
        SubScreen(kicker: "Preferences", title: "Notifications") {
            VStack(alignment: .leading, spacing: 0) {
                Kicker("Your searches").padding(.bottom, 4)
                Rule()
                ToggleRow(title: "New listings", detail: "As soon as one matches a saved search", isOn: $newListings)
                ToggleRow(title: "Price drops", detail: "On homes you have saved", isOn: $priceDrops)

                Kicker("Tours").padding(.top, 22).padding(.bottom, 4)
                Rule()
                ToggleRow(title: "Tour updates", detail: "Confirmations, changes and reminders", isOn: $tourUpdates)
                ToggleRow(title: "Agent messages", detail: "Replies from a leasing agent", isOn: $agentMessages)

                Kicker("From Abode").padding(.top, 22).padding(.bottom, 4)
                Rule()
                ToggleRow(title: "Weekly digest", detail: "A quiet summary each Thursday", isOn: $weeklyDigest)
                ToggleRow(title: "Product news", detail: "Rarely, and never boosted posts", isOn: $productNews)

                Text("Tour updates stay on while you have a pending request.")
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.ink(0.5))
                    .padding(.top, 16)
            }
        }
    }
}

/// A labelled switch row. A `View` struct (not an inline func) so each row's
/// generic type stays shallow — a screen of these inlined overflows SkipFuse's
/// metadata instantiation on Android.
struct ToggleRow: View {
    var title: String
    var detail: String
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.prose(15)).foregroundStyle(DS.Colors.text)
                    Text(detail)
                        .font(.prose(11.5))
                        .foregroundStyle(DS.Colors.ink(0.55))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 12)
                AbodeSwitch(isOn: $isOn)
            }
            .padding(.vertical, 10)

            Rule()
        }
    }
}

