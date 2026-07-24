import SwiftUI

/// 1d — Filters, the refine sheet.
struct FilterSheet: View {
    @Environment(AppState.self) private var state
    @Environment(\.dismiss) private var dismiss

    @State private var showingDatePicker = false

    private let allAmenities = [
        "Laundry", "Pet-friendly", "Doorman", "Outdoor",
        "Dishwasher", "Elevator", "Parking",
    ]

    private var matchCount: Int { state.filteredListings.count }

    var body: some View {
        @Bindable var state = state

        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Refine")
                            .font(.serifDisplay(28))
                            .foregroundStyle(DS.Colors.text)
                        Spacer()
                        Button("Reset") { state.resetFilters() }
                            .font(.prose(12))
                            .tracking(0.48)
                            .foregroundStyle(DS.Colors.accent)
                    }
                    .padding(.bottom, 6)

                    Rule().padding(.top, 12).padding(.bottom, 18)

                    Kicker("Monthly rent").padding(.bottom, 12)

                    HStack(spacing: 10) {
                        Field(label: "Min") {
                            Text(state.minRent.usd).font(.prose(14))
                        }
                        Text("—").foregroundStyle(DS.Colors.ink(0.4))
                        Field(label: "Max") {
                            Text(state.maxRent.usd).font(.prose(14))
                        }
                    }
                    .padding(.bottom, 10)

                    RentRangeSlider(
                        minRent: $state.minRent,
                        maxRent: $state.maxRent,
                        bounds: 1_500...7_000
                    )
                    .padding(.horizontal, 4)
                    .padding(.top, 16)
                    .padding(.bottom, 22)

                    Kicker("Bedrooms").padding(.bottom, 12)

                    BedroomPicker(selection: $state.bedrooms).padding(.bottom, 22)

                    Kicker("Amenities").padding(.bottom, 12)

                    FlowLayout(spacing: 8) {
                        ForEach(allAmenities, id: \.self) { amenity in
                            Button {
                                if state.amenities.contains(amenity) {
                                    state.amenities.remove(amenity)
                                } else {
                                    state.amenities.insert(amenity)
                                }
                            } label: {
                                Tag(
                                    text: amenity,
                                    style: state.amenities.contains(amenity) ? .accent : .neutral
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.bottom, 22)

                    Kicker("Move-in by").padding(.bottom, 12)

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { showingDatePicker.toggle() }
                    } label: {
                        HStack {
                            Text(state.moveInBy, format: .dateTime.month(.wide).day().year())
                                .font(.prose(14))
                                .foregroundStyle(DS.Colors.text)
                            Spacer()
                            Image(systemName: "calendar")
                                .font(.system(size: 14, weight: .light))
                                .foregroundStyle(DS.Colors.accent)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .frame(minHeight: 36)
                        .contentShape(Rectangle())
                        .overlay {
                            RoundedRectangle(cornerRadius: DS.Radius.md)
                                .stroke(
                                    showingDatePicker ? DS.Colors.accent : DS.Colors.divider,
                                    lineWidth: 1
                                )
                        }
                    }
                    .buttonStyle(.plain)

                    if showingDatePicker {
                        DatePicker(
                            "",
                            selection: $state.moveInBy,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .tint(DS.Colors.accent)
                        .padding(.top, 8)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)
                .padding(.bottom, 30)
            }

            VStack(spacing: 0) {
                AbodeButton(
                    title: matchCount == 0
                        ? "No rentals match"
                        : "Show \(matchCount) rental\(matchCount == 1 ? "" : "s")",
                    style: .primary,
                    block: true
                ) {
                    dismiss()
                }
                .disabled(matchCount == 0)
                .opacity(matchCount == 0 ? 0.45 : 1)
            }
            .padding(.horizontal, 22)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .background(DS.Colors.bg)
            .overlay(alignment: .top) { Rule() }
        }
        .background(DS.Colors.bg)
    }
}

/// The bedrooms segment. Unlike the other segmented controls this one is
/// clearable — tapping the active option drops back to "any", which the design
/// has no affordance for but the filter plainly needs.
struct BedroomPicker: View {
    @Binding var selection: BedroomFilter?

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(BedroomFilter.allCases.enumerated()), id: \.offset) { index, option in
                let isSelected = selection == option

                Button {
                    selection = isSelected ? nil : option
                } label: {
                    Text(option.label)
                        .font(.prose(13))
                        .foregroundStyle(isSelected ? DS.Colors.accent : DS.Colors.text)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .overlay {
                    if isSelected { Rectangle().stroke(DS.Colors.accent, lineWidth: 1) }
                }
                .overlay(alignment: .leading) {
                    if index > 0 {
                        Rectangle().fill(DS.Colors.divider).frame(width: 1)
                    }
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.md).stroke(DS.Colors.divider, lineWidth: 1)
        }
    }
}

/// A two-handle range slider drawn from the system's own parts: a neutral
/// track, a gold selected span and two ringed handles.
struct RentRangeSlider: View {
    @Binding var minRent: Int
    @Binding var maxRent: Int
    var bounds: ClosedRange<Int>
    var step: Int = 50

    private enum Handle { case lower, upper }
    @State private var dragging: Handle?

    private func fraction(_ value: Int) -> CGFloat {
        let span = CGFloat(bounds.upperBound - bounds.lowerBound)
        return CGFloat(value - bounds.lowerBound) / span
    }

    private func value(at fraction: CGFloat) -> Int {
        let span = CGFloat(bounds.upperBound - bounds.lowerBound)
        let raw = CGFloat(bounds.lowerBound) + fraction * span
        let stepped = (raw / CGFloat(step)).rounded() * CGFloat(step)
        return min(max(Int(stepped), bounds.lowerBound), bounds.upperBound)
    }

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let lower = fraction(minRent) * width
            let upper = fraction(maxRent) * width

            ZStack(alignment: .leading) {
                Capsule()
                    .fill(DS.Colors.neutral200)
                    .frame(height: 4)

                Capsule()
                    .fill(DS.Colors.accent)
                    .frame(width: max(0, upper - lower), height: 4)
                    .offset(x: lower)

                handle.position(x: lower, y: 12)
                handle.position(x: upper, y: 12)
            }
            .frame(height: 24)
            // One gesture on the whole track, so `location` is measured in the
            // track's own space. Per-handle gestures report coordinates local to
            // the handle, which made every drag jump to the wrong value.
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let x = drag.location.x
                        let target = dragging
                            ?? (abs(x - lower) <= abs(x - upper) ? .lower : .upper)
                        dragging = target

                        let next = value(at: min(max(0, x / width), 1))
                        switch target {
                        case .lower: minRent = min(next, maxRent - step)
                        case .upper: maxRent = max(next, minRent + step)
                        }
                    }
                    .onEnded { _ in dragging = nil }
            )
        }
        .frame(height: 24)
    }

    private var handle: some View {
        Circle()
            .fill(DS.Colors.bg)
            .frame(width: 14, height: 14)
            .overlay { Circle().stroke(DS.Colors.accent, lineWidth: 2) }
    }
}

/// Wrapping row layout for tag clusters.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth == .infinity ? x : maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    FilterSheet().environment(AppState())
}
