import SwiftUI

/// Not drawn in the design — the profile links to it.
struct HelpView: View {
    @Environment(\.openURL) var openURL
    // Index rather than a UUID id: SkipFuse's Compose recomposition is more
    // reliable keyed on a stable Int than on a per-item UUID here.
    @State var expandedIndex: Int?

    private struct Question: Identifiable, Hashable {
        var id = UUID()
        var ask: String
        var answer: String
    }

    private let questions: [Question] = [
        .init(
            ask: "What is a broker fee?",
            answer: """
                A one-off charge for the agent who lets the apartment, usually \
                between one month's rent and 15% of the annual rent. Listings \
                marked no fee carry none.
                """
        ),
        .init(
            ask: "What is the 40× rule?",
            answer: """
                Most landlords here want your annual gross income to be at least \
                forty times the monthly rent. A guarantor can stand in if you fall \
                short.
                """
        ),
        .init(
            ask: "What do I need to move in?",
            answer: """
                Typically the first month, the last month and one month's deposit \
                up front, plus the documents on your renter profile.
                """
        ),
        .init(
            ask: "Can I tour without applying?",
            answer: """
                Yes. Requesting a tour commits you to nothing — it asks the agent \
                for a time, and either of you can withdraw.
                """
        ),
    ]

    var body: some View {
        SubScreen(kicker: "Help", title: "Questions & contact") {
            VStack(alignment: .leading, spacing: 0) {
                Kicker("Common questions").padding(.bottom, 4)
                Rule()

                ForEach(Array(questions.enumerated()), id: \.offset) { index, question in
                    let isOpen = expandedIndex == index
                    VStack(alignment: .leading, spacing: 0) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                expandedIndex = isOpen ? nil : index
                            }
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Text(question.ask)
                                    .font(.prose(15))
                                    .foregroundStyle(DS.Colors.text)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                                Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(DS.Colors.accent)
                                    .padding(.top, 4)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 14)
                        }
                        .buttonStyle(.plain)

                        if isOpen {
                            JustifiedText(text: question.answer, size: 13)
                                .padding(.bottom, 14)
                        }

                        Rule()
                    }
                }

                Kicker("Contact").padding(.top, 22).padding(.bottom, 4)
                Rule()

                contactRow("Email us", "hello@abode.example", "envelope") {
                    if let url = URL(string: "mailto:hello@abode.example") { openURL(url) }
                }
                contactRow("Call the office", "Weekdays, 9–6", "phone") {
                    if let url = URL(string: "tel://15550100") { openURL(url) }
                }

                Text("Abode · v2.4 · Brooklyn")
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.ink(0.4))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 24)
            }
        }
    }

    private func contactRow(
        _ title: String,
        _ detail: String,
        _ symbol: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 12) {
                    Image(systemName: symbol)
                        .font(.system(size: 15, weight: .light))
                        .foregroundStyle(DS.Colors.accent)
                        .frame(width: 22)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(title).font(.prose(15)).foregroundStyle(DS.Colors.text)
                        Text(detail)
                            .font(.prose(11.5))
                            .foregroundStyle(DS.Colors.ink(0.55))
                    }

                    Spacer(minLength: 0)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(DS.Colors.ink(0.35))
                }
                .padding(.vertical, 12)

            }
            .buttonStyle(.plain)

            Rule()
        }
    }
}

