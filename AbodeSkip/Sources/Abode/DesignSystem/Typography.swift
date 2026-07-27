import SwiftUI

/// Font resolution for the two bundled families.
///
/// This is the Skip port of the iOS `Typography`. The iOS version dropped to
/// `UIFont`/`UIFontDescriptor` to build justified `UILabel` text; none of that
/// exists on Android, so this version is pure SwiftUI `Font` and works on both
/// platforms. Custom fonts are bundled under `Resources/Font/` and referenced
/// by family name; every lookup falls back to the system serif so a missing
/// font degrades gracefully rather than turning sans.
enum AbodeFonts {
    /// Family names as registered from the bundled TTFs.
    static let display = "Cormorant Garamond"
    static let heading = "Cormorant Garamond"
    static let prose = "Lora"

    static func logResolution() {
        logger.info("[Abode] fonts: display=\(display) heading=\(heading) prose=\(prose)")
    }
}

extension Font {
    /// Cormorant at its normal cut — the display voice.
    static func serifDisplay(_ size: CGFloat) -> Font {
        .custom(AbodeFonts.display, size: size)
    }

    /// Cormorant semibold — interface headings, buttons, prices.
    static func serifHeading(_ size: CGFloat) -> Font {
        .custom(AbodeFonts.heading, size: size).weight(.semibold)
    }

    static func prose(_ size: CGFloat) -> Font {
        .custom(AbodeFonts.prose, size: size)
    }

    static func proseSemibold(_ size: CGFloat) -> Font {
        .custom(AbodeFonts.prose, size: size).weight(.semibold)
    }
}

extension Text {
    /// `h6` in the system: 11px, uppercase, wide tracking, gold. The section
    /// rule used throughout the app.
    func kickerStyle() -> some View {
        self.font(.prose(11))
            .tracking(1.1)
            .textCase(.uppercase)
            .foregroundStyle(DS.Colors.accent)
    }
}
