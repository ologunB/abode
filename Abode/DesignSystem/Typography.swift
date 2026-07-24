import SwiftUI
import UIKit

/// Font resolution for the two bundled families.
///
/// Both files are variable fonts. Cormorant Garamond carries PostScript names
/// for its named instances, so `CormorantGaramond-SemiBold` resolves directly;
/// Lora's instances do not, so its weights come from the family name plus a
/// weight trait. Every lookup falls back to the system serif, which keeps the
/// app legible if font registration ever fails rather than silently reverting
/// to a sans-serif and quietly wrecking the look.
enum AbodeFonts {

    private static func firstAvailable(_ names: [String]) -> String? {
        names.first { UIFont(name: $0, size: 12) != nil }
    }

    static let displayName = firstAvailable([
        "CormorantGaramond-Regular",
        "Cormorant Garamond",
        "CormorantGaramond-Light",
    ])

    static let headingName = firstAvailable([
        "CormorantGaramond-SemiBold",
        "CormorantGaramond-Regular",
        "Cormorant Garamond",
    ])

    static let proseName = firstAvailable([
        "Lora-Regular",
        "Lora",
    ])

    /// Reports what actually resolved. Called once at launch so a missing font
    /// shows up in the console instead of as a mysteriously wrong screenshot.
    static func logResolution() {
        print("[Abode] display=\(displayName ?? "‹system serif›") " +
              "heading=\(headingName ?? "‹system serif›") " +
              "prose=\(proseName ?? "‹system serif›")")
    }

    static func uiProse(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        if let proseName, let base = UIFont(name: proseName, size: size) {
            guard weight != .regular else { return base }
            let descriptor = base.fontDescriptor.addingAttributes([
                .traits: [UIFontDescriptor.TraitKey.weight: weight]
            ])
            return UIFont(descriptor: descriptor, size: size)
        }
        return UIFont(
            descriptor: UIFont.systemFont(ofSize: size, weight: weight)
                .fontDescriptor.withDesign(.serif) ?? UIFont.systemFont(ofSize: size).fontDescriptor,
            size: size
        )
    }
}

extension Font {
    /// Cormorant at its normal cut — the display voice. Per the system's own
    /// note, headline sizes go lighter than the interface headings do.
    static func serifDisplay(_ size: CGFloat) -> Font {
        if let name = AbodeFonts.displayName { return .custom(name, fixedSize: size) }
        return .system(size: size, weight: .regular, design: .serif)
    }

    /// Cormorant semibold — interface headings, buttons, prices.
    static func serifHeading(_ size: CGFloat) -> Font {
        if let name = AbodeFonts.headingName { return .custom(name, fixedSize: size) }
        return .system(size: size, weight: .semibold, design: .serif)
    }

    static func prose(_ size: CGFloat) -> Font {
        if let name = AbodeFonts.proseName { return .custom(name, fixedSize: size) }
        return .system(size: size, weight: .regular, design: .serif)
    }

    static func proseSemibold(_ size: CGFloat) -> Font {
        if let name = AbodeFonts.proseName {
            return .custom(name, fixedSize: size).weight(.semibold)
        }
        return .system(size: size, weight: .semibold, design: .serif)
    }
}

extension Text {
    /// `h6` in the system: 11px, uppercase, wide tracking, gold. Used as the
    /// section rule throughout the app.
    func kickerStyle() -> some View {
        self.font(.prose(11))
            .tracking(1.1)
            .textCase(.uppercase)
            .foregroundStyle(DS.Colors.accent)
    }
}
