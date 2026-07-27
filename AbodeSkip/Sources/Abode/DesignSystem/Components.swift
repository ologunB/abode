import SwiftUI

// MARK: - Tags

struct Tag: View {
    enum Style {
        case accent, accent2, neutral, outline
        /// The gallery's inverted variant, used on the dark ground.
        case outlineLight
    }

    var text: String
    var style: Style = .neutral

    private var foreground: Color {
        switch style {
        case .accent: DS.Colors.accent800
        case .accent2: DS.Colors.accent2_800
        case .neutral: DS.Colors.neutral800
        case .outline: DS.Colors.accent
        case .outlineLight: DS.Colors.accent200
        }
    }

    private var background: Color {
        switch style {
        case .accent: DS.Colors.accent100
        case .accent2: DS.Colors.accent2_100
        case .neutral: DS.Colors.neutral100
        case .outline, .outlineLight: .clear
        }
    }

    private var border: Color? {
        switch style {
        case .outline: DS.Colors.accent
        case .outlineLight: DS.Colors.accent300
        default: nil
        }
    }

    var body: some View {
        Text(text)
            .font(.prose(11))
            .tracking(0.22)
            .foregroundStyle(foreground)
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.tag))
            .overlay {
                if let border {
                    RoundedRectangle(cornerRadius: DS.Radius.tag).stroke(border, lineWidth: 1)
                }
            }
    }
}

// MARK: - Buttons

struct AbodeButton: View {
    enum Style { case primary, secondary, ghost }

    var title: String
    var style: Style = .primary
    var block: Bool = false
    var action: () -> Void

    private var foreground: Color {
        switch style {
        case .primary, .ghost: DS.Colors.accent
        case .secondary: DS.Colors.text
        }
    }

    private var border: Color {
        switch style {
        case .primary: DS.Colors.accent
        case .secondary: DS.Colors.divider
        case .ghost: .clear
        }
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.serifHeading(14))
                .foregroundStyle(foreground)
                .frame(maxWidth: block ? .infinity : nil)
                .padding(.horizontal, DS.Space.s3 * 1.2)
                .padding(.vertical, DS.Space.s2)

        }
        .buttonStyle(.plain)
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.md).stroke(border, lineWidth: 1)
        }
    }
}

/// The 36×36 bordered icon button (`.btn-icon`).
struct AbodeIconButton: View {
    var systemImage: String
    var tint: Color = DS.Colors.text
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .light))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)

        }
        .buttonStyle(.plain)
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.md).stroke(DS.Colors.divider, lineWidth: 1)
        }
    }
}

/// The translucent circular control that floats over the listing hero.
struct FloatingCircleButton: View {
    var systemImage: String
    var tint: Color = DS.Colors.text
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(tint)
                .frame(width: 38, height: 38)
                .background(DS.Colors.bg.opacity(0.85), in: Circle())

        }
        .buttonStyle(.plain)
    }
}

// MARK: - Segmented control

/// The `.seg` control: a hairline-bordered row whose selected option is marked
/// by an inset gold rule rather than a filled pill.
struct SegmentedControl<Value: Hashable>: View {
    var options: [(value: Value, label: String)]
    @Binding var selection: Value
    /// Onboarding uses intrinsic widths; the sheets stretch each option.
    var fillsWidth: Bool = true

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(options.enumerated()), id: \.offset) { index, option in
                let isSelected = option.value == selection

                Button {
                    selection = option.value
                } label: {
                    Text(option.label)
                        .font(.prose(13))
                        .foregroundStyle(isSelected ? DS.Colors.accent : DS.Colors.text)
                        .frame(maxWidth: fillsWidth ? .infinity : nil)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)

                }
                .buttonStyle(.plain)
                .overlay {
                    Rectangle().stroke(isSelected ? DS.Colors.accent : Color.clear, lineWidth: 1)
                }
                .overlay(alignment: .leading) {
                    Rectangle().fill(index > 0 ? DS.Colors.divider : Color.clear).frame(width: 1)
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.md))
        .overlay {
            RoundedRectangle(cornerRadius: DS.Radius.md).stroke(DS.Colors.divider, lineWidth: 1)
        }
    }
}

// MARK: - Fields

/// A labelled field. The design shows these as static values rather than live
/// inputs on most screens, so the value is a view slot.
struct Field<Content: View>: View {
    var label: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.prose(12))
                .foregroundStyle(DS.Colors.ink(0.7))
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(minHeight: 36, alignment: .leading)
                .overlay {
                    RoundedRectangle(cornerRadius: DS.Radius.md)
                        .stroke(DS.Colors.divider, lineWidth: 1)
                }
        }
    }
}

/// A live currency input styled as `.input`, used on the affordability screen.
struct CurrencyField: View {
    var label: String
    @Binding var amount: Int

    var body: some View {
        Field(label: label) {
            TextField(
                "",
                value: $amount,
                format: .currency(code: "USD")
                    .precision(.fractionLength(0))
                    .locale(Locale(identifier: "en_US"))
            )
            .numberPadKeyboard()
            .compactField()
            .font(.serifHeading(16))
            .foregroundStyle(DS.Colors.text)
            .tint(DS.Colors.accent)
        }
    }
}

// MARK: - Structure

/// The uppercase gold section label used to divide every screen.
struct Kicker: View {
    var text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).kickerStyle()
    }
}

/// `.hr` — a hairline rule.
struct Rule: View {
    var body: some View {
        Rectangle()
            .fill(DS.Colors.divider)
            .frame(height: 1)
    }
}

/// A wrapping cluster, packing string items into rows of a fixed count.
///
/// The iOS app uses a measuring `Layout` (`FlowLayout`) for this, but SkipSwiftUI
/// doesn't expose the `Layout` protocol. Our clusters (amenities, filter chips)
/// are short, so fixed-count rows read the same.
struct WrapRow<Content: View>: View {
    var items: [String]
    var perRow: Int = 3
    var spacing: CGFloat = 8
    @ViewBuilder var content: (String) -> Content

    private var rows: [[String]] {
        stride(from: 0, to: items.count, by: perRow).map { start in
            Array(items[start..<min(start + perRow, items.count)])
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: spacing) {
                    ForEach(row, id: \.self) { content($0) }
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

/// One cell of the beds / bath / sqft / built row on the listing detail.
struct StatColumn: View {
    var value: String
    var label: String

    var body: some View {
        VStack(spacing: 0) {
            Text(value)
                .font(.serifDisplay(22))
                .foregroundStyle(DS.Colors.text)
            Text(label)
                .font(.prose(10))
                .tracking(0.8)
                .textCase(.uppercase)
                .foregroundStyle(DS.Colors.ink(0.5))
        }
        .frame(maxWidth: .infinity)
    }
}

/// A price with a smaller, muted `/mo` suffix.
struct PriceLabel: View {
    var amount: Int
    var size: CGFloat
    var showsPerMonth: Bool = false
    /// The design sets the `/mo` suffix per usage rather than at a fixed ratio
    /// — 12 against 19 on the feed, 16 against 44 on the affordability figure.
    var perMonthSize: CGFloat?
    var color: Color = DS.Colors.text

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(amount.usd)
                .font(.serifDisplay(size))

                .foregroundStyle(color)
            if showsPerMonth {
                Text("/mo")
                    .font(.prose(perMonthSize ?? size * 0.6))
                    .foregroundStyle(DS.Colors.ink(0.5))
            }
        }
    }
}

/// The wordmark: letterspaced small caps.
struct Wordmark: View {
    var size: CGFloat = 15
    var tracking: CGFloat = 4.5
    var color: Color = DS.Colors.text

    var body: some View {
        Text("Abode")
            .font(.serifHeading(size))
            .tracking(tracking)
            .textCase(.uppercase)
            .foregroundStyle(color)
    }
}

/// The design's own switch: a 42×24 pill with a 20pt knob.
///
/// Not a `Toggle`. The native iOS 26 switch is considerably larger and carries
/// its own material, which reads as a system control dropped into an otherwise
/// hand-drawn interface.
struct AbodeSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { isOn.toggle() }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? DS.Colors.accent : DS.Colors.neutral300)
                    .frame(width: 42, height: 24)
                Circle()
                    .fill(.white)
                    .frame(width: 20, height: 20)
                    .padding(2)
            }
        }
        .buttonStyle(.plain)
    }
}

/// The grab handle on the map and filter sheets.
struct SheetGrabber: View {
    var body: some View {
        Capsule()
            .fill(DS.Colors.divider)
            .frame(width: 38, height: 4)
    }
}
