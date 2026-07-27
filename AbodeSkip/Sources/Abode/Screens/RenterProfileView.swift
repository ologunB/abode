import SwiftUI

/// Not drawn in the design. The profile links to it and reports "82% complete",
/// so this shows what makes up that number, built from existing components.
struct RenterProfileView: View {
    @State var documents: [Document] = [
        .init(name: "Photo ID", detail: "Driver's licence · uploaded", isDone: true),
        .init(name: "Proof of income", detail: "Two most recent payslips", isDone: true),
        .init(name: "Employment letter", detail: "On company letterhead", isDone: true),
        .init(name: "Credit report", detail: "Soft check, no impact", isDone: true),
        .init(name: "Landlord reference", detail: "Not yet added", isDone: false),
    ]

    @State var guarantor = false

    struct Document: Identifiable, Hashable {
        var id = UUID()
        var name: String
        var detail: String
        var isDone: Bool
    }

    private var completion: Int {
        guard !documents.isEmpty else { return 0 }
        let done = documents.filter(\.isDone).count
        return Int((Double(done) / Double(documents.count) * 100).rounded())
    }

    var body: some View {
        SubScreen(kicker: "Renter profile", title: "Your papers") {
            VStack(alignment: .leading, spacing: 0) {
                VStack(spacing: 0) {
                    Kicker("\(completion)% complete").padding(.bottom, 10)

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule().fill(DS.Colors.neutral200)
                            Capsule()
                                .fill(DS.Colors.accent)
                                .frame(width: geometry.size.width * Double(completion) / 100)
                        }
                    }
                    .frame(height: 6)
                }
                .padding(.bottom, 4)

                Text("A complete profile lets an agent answer in hours rather than days.")
                    .font(.prose(12))
                    .foregroundStyle(DS.Colors.ink(0.6))
                    .padding(.top, 10)
                    .padding(.bottom, 22)

                Kicker("Documents").padding(.bottom, 4)

                Rule()

                ForEach($documents) { $document in
                    VStack(spacing: 0) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) { document.isDone.toggle() }
                        } label: {
                            HStack(spacing: 12) {
                                // "circle" (unchecked) has no Android glyph, so
                                // the empty state is a drawn ring; the done state
                                // keeps the mapped checkmark.circle.fill.
                                Group {
                                    if document.isDone {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 18, weight: .light))
                                            .foregroundStyle(DS.Colors.accent)
                                    } else {
                                        Circle()
                                            .stroke(DS.Colors.ink(0.3), lineWidth: 1.5)
                                            .frame(width: 18, height: 18)
                                    }
                                }

                                VStack(alignment: .leading, spacing: 1) {
                                    Text(document.name)
                                        .font(.prose(15))
                                        .foregroundStyle(DS.Colors.text)
                                    Text(document.detail)
                                        .font(.prose(11.5))
                                        .foregroundStyle(DS.Colors.ink(0.55))
                                }

                                Spacer(minLength: 0)
                            }
                            .padding(.vertical, 12)

                        }
                        .buttonStyle(.plain)

                        Rule()
                    }
                }

                Kicker("Also").padding(.top, 22).padding(.bottom, 4)

                Rule()

                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("I have a guarantor").font(.prose(15))
                        Text("Useful under the 40× income rule")
                            .font(.prose(11.5))
                            .foregroundStyle(DS.Colors.ink(0.55))
                    }
                    Spacer()
                    AbodeSwitch(isOn: $guarantor)
                }
                .padding(.vertical, 10)

                Rule()
            }
        }
    }
}

