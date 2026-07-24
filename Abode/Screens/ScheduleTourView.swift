import SwiftUI

/// 1h — Schedule a tour: the agent, the day, the time.
struct ScheduleTourView: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    var listing: Listing
    @State private var kind: TourKind = .inPerson
    @State private var selectedDay = 1
    @State private var selectedSlot: Int? = 1
    @State private var note = ""
    @FocusState private var noteFocused: Bool

    private let agent = SampleData.agent

    private struct Day: Hashable {
        var weekday: String
        var number: Int
    }

    private let days: [Day] = [
        .init(weekday: "Thu", number: 24),
        .init(weekday: "Fri", number: 25),
        .init(weekday: "Sat", number: 26),
        .init(weekday: "Sun", number: 27),
    ]

    private let noteFieldID = "note-field"

    private let slots = ["10:00", "11:30", "1:00", "2:30", "4:00", "5:30"]
    /// The last slot is drawn as taken in the design.
    private let unavailableSlots: Set<Int> = [5]

    private var requestLabel: String {
        let day = days[selectedDay]
        guard let selectedSlot else { return "Choose a time" }
        return "Request \(day.weekday) \(day.number) at \(slots[selectedSlot])"
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollViewReader { proxy in
                ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    AgentCard(agent: agent).padding(.bottom, 20)

                    SegmentedControl(
                        options: [(TourKind.inPerson, "In person"), (TourKind.video, "Video call")],
                        selection: $kind
                    )
                    .padding(.bottom, 20)

                    Kicker("Choose a day").padding(.bottom, 12)
                    dayPicker.padding(.bottom, 22)

                    Kicker("Available times").padding(.bottom, 12)
                    timeGrid.padding(.bottom, 22)

                    Field(label: "A note for \(agent.firstName) (optional)") {
                        TextField("Hoping to see the garden room…", text: $note, axis: .vertical)
                            .font(.prose(14))
                            .lineLimit(3...)
                            .tint(DS.Colors.accent)
                            .focused($noteFocused)
                    }
                    .id(noteFieldID)
                }
                .padding(.horizontal, 22)
                .padding(.top, 12)
                .padding(.bottom, 16)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: noteFocused) { _, focused in
                    guard focused else { return }
                    // Nudge it clear of the keyboard; SwiftUI's own avoidance
                    // does most of the work, so anchor at the bottom rather
                    // than centring, which over-scrolls the short form.
                    withAnimation(.easeOut(duration: 0.3)) {
                        proxy.scrollTo(noteFieldID, anchor: .bottom)
                    }
                }
            }

            VStack(spacing: 0) {
                AbodeButton(title: requestLabel, style: .primary, block: true) {
                    guard let selectedSlot else { return }
                    let day = days[selectedDay]
                    state.requestTour(
                        listing: listing,
                        kind: kind,
                        weekday: day.weekday,
                        dayNumber: day.number,
                        time: slots[selectedSlot],
                        note: note.trimmingCharacters(in: .whitespacesAndNewlines)
                    )
                    dismiss()
                }
                .disabled(selectedSlot == nil)
                .opacity(selectedSlot == nil ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .overlay(alignment: .top) { Rule() }
        }
        .background(DS.Colors.bg)
        .onAppear {
            #if DEBUG
            if DebugScreen.focusesField { noteFocused = true }
            #endif
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(DS.Colors.text)
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Kicker("Schedule a tour")
            Text(listing.name)
                .font(.serifDisplay(29))
                .foregroundStyle(DS.Colors.text)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22)
        .padding(.bottom, 8)
    }

    private var dayPicker: some View {
        HStack(spacing: 8) {
            ForEach(Array(days.enumerated()), id: \.offset) { index, day in
                let isSelected = index == selectedDay

                Button {
                    selectedDay = index
                } label: {
                    VStack(spacing: 0) {
                        Text(day.weekday)
                            .font(.prose(10))
                            .textCase(.uppercase)
                            .foregroundStyle(isSelected ? DS.Colors.accent800 : DS.Colors.ink(0.5))
                        Text("\(day.number)")
                            .font(.serifDisplay(19))
                            .foregroundStyle(isSelected ? DS.Colors.accent800 : DS.Colors.text)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(isSelected ? DS.Colors.accent100 : .clear)
                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
                    .overlay {
                        RoundedRectangle(cornerRadius: DS.Radius.md)
                            .stroke(isSelected ? DS.Colors.accent : DS.Colors.divider, lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var timeGrid: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
            spacing: 8
        ) {
            ForEach(Array(slots.enumerated()), id: \.offset) { index, slot in
                let isSelected = index == selectedSlot
                let isTaken = unavailableSlots.contains(index)

                Button {
                    selectedSlot = index
                } label: {
                    Text(slot)
                        .font(.serifDisplay(14))
                        .foregroundStyle(
                            isTaken ? DS.Colors.ink(0.3)
                                : (isSelected ? DS.Colors.accent800 : DS.Colors.text)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(isSelected ? DS.Colors.accent100 : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
                        .overlay {
                            RoundedRectangle(cornerRadius: DS.Radius.md)
                                .stroke(isSelected ? DS.Colors.accent : DS.Colors.divider, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .disabled(isTaken)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ScheduleTourView(listing: SampleData.alderman)
    }
}
