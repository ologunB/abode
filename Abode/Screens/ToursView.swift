import SwiftUI

/// The Tours tab. The design specifies the tab and the "1 pending" state on the
/// profile, but never draws this screen — so it is assembled from components the
/// system already defines rather than invented.
struct ToursView: View {
    @Environment(AppState.self) private var state
    @State private var pendingCancellation: TourRequest?

    private var active: [TourRequest] { state.pendingTours }
    private var cancelled: [TourRequest] {
        state.tourRequests.filter { $0.status == .cancelled }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tours")
                    .font(.serifDisplay(33))
                    .foregroundStyle(DS.Colors.text)
                Text(subtitle)
                    .font(.prose(12.5))
                    .foregroundStyle(DS.Colors.ink(0.55))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 10)

            ScrollView {
                if state.tourRequests.isEmpty {
                    EmptyState(
                        title: "No tours yet",
                        message: "Find somewhere you like and request a viewing — it will show here.",
                        actionTitle: "Browse rentals"
                    ) {
                        state.selectedTab = .home
                    }
                    .padding(.top, 60)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        if !active.isEmpty {
                            Kicker("Requested").padding(.bottom, 12)
                            VStack(spacing: 16) {
                                ForEach(active) { request in
                                    TourRow(request: request) {
                                        pendingCancellation = request
                                    }
                                }
                            }
                        }

                        if !cancelled.isEmpty {
                            Kicker("Withdrawn")
                                .padding(.top, active.isEmpty ? 0 : 24)
                                .padding(.bottom, 12)
                            VStack(spacing: 16) {
                                ForEach(cancelled) { request in
                                    TourRow(request: request, onCancel: nil)
                                        .opacity(0.5)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
            }
        }
        .background(DS.Colors.bg)
        .navigationBarHidden(true)
        .confirmationDialog(
            "Withdraw this tour request?",
            isPresented: Binding(
                get: { pendingCancellation != nil },
                set: { if !$0 { pendingCancellation = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Withdraw request", role: .destructive) {
                if let pendingCancellation { state.cancelTour(pendingCancellation) }
                pendingCancellation = nil
            }
            Button("Keep it", role: .cancel) { pendingCancellation = nil }
        }
    }

    private var subtitle: String {
        let pending = active.filter { $0.status == .pending }.count
        let confirmed = active.filter { $0.status == .confirmed }.count
        return "\(pending) pending · \(confirmed) confirmed"
    }
}

private struct TourRow: View {
    @Environment(AppState.self) private var state
    var request: TourRequest
    var onCancel: (() -> Void)?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ListingPlate(gradient: request.gradient)
                .frame(width: 84, height: 66)

            VStack(alignment: .leading, spacing: 2) {
                Text(request.listingName)
                    .font(.proseSemibold(16))
                    .foregroundStyle(DS.Colors.text)

                Text(request.summary)
                    .font(.prose(12))
                    .foregroundStyle(DS.Colors.ink(0.6))

                if request.status == .cancelled {
                    Text("Withdrawn")
                        .font(.prose(11))
                        .foregroundStyle(DS.Colors.ink(0.5))
                        .padding(.top, 3)
                } else {
                    Text("Awaiting \(SampleData.agent.firstName)'s confirmation")
                        .font(.prose(11))
                        .foregroundStyle(DS.Colors.accent)
                        .padding(.top, 3)
                }

                if !request.note.isEmpty {
                    Text("“\(request.note)”")
                        .font(.prose(11))
                        .foregroundStyle(DS.Colors.ink(0.5))
                        .padding(.top, 3)
                }

                if let onCancel {
                    Button("Withdraw", action: onCancel)
                        .font(.prose(11))
                        .foregroundStyle(DS.Colors.accent)
                        .padding(.top, 6)
                }
            }

            Spacer(minLength: 0)
        }
    }
}

#Preview {
    NavigationStack { ToursView() }.environment(AppState())
}
