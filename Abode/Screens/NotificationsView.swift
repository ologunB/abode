import SwiftUI

/// Not drawn in the design — the profile links to it. Built from the system's
/// own switch and rules.
struct NotificationsView: View {
    @State private var newListings = true
    @State private var priceDrops = true
    @State private var tourUpdates = true
    @State private var agentMessages = true
    @State private var weeklyDigest = false
    @State private var productNews = false

    var body: some View {
        SubScreen(kicker: "Preferences", title: "Notifications") {
            VStack(alignment: .leading, spacing: 0) {
                Kicker("Your searches").padding(.bottom, 4)
                Rule()
                row("New listings", "As soon as one matches a saved search", $newListings)
                row("Price drops", "On homes you have saved", $priceDrops)

                Kicker("Tours").padding(.top, 22).padding(.bottom, 4)
                Rule()
                row("Tour updates", "Confirmations, changes and reminders", $tourUpdates)
                row("Agent messages", "Replies from a leasing agent", $agentMessages)

                Kicker("From Abode").padding(.top, 22).padding(.bottom, 4)
                Rule()
                row("Weekly digest", "A quiet summary each Thursday", $weeklyDigest)
                row("Product news", "Rarely, and never boosted posts", $productNews)

                Text("Tour updates stay on while you have a pending request.")
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.ink(0.5))
                    .padding(.top, 16)
            }
        }
    }

    private func row(_ title: String, _ detail: String, _ binding: Binding<Bool>) -> some View {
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
                AbodeSwitch(isOn: binding)
            }
            .padding(.vertical, 10)

            Rule()
        }
    }
}

#Preview {
    NavigationStack { NotificationsView() }
}
