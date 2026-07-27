import SwiftUI

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// Tokens transcribed from the Classical design system (`_ds/…/styles.css`).
///
/// The palette is literal sRGB rather than system semantic colours: the design
/// ships light-only, and the two "dark" screens (gallery, filter scrim) are
/// scrims painted with `neutral900`, not a second colour scheme.
enum DS {

    enum Colors {
        static let bg = Color(hex: 0xF3_F2_F2)
        static let surface = Color(hex: 0xEA_E9_E9)
        static let text = Color(hex: 0x20_1F_1D)
        static let accent = Color(hex: 0xB6_82_35)
        static let accent2 = Color(hex: 0xAC_80_3E)
        static let divider = Color(hex: 0x20_1F_1D, opacity: 0.16)

        /// Body ink at partial alpha — the design leans on this constantly for
        /// secondary copy (`rgba(32,31,29,.6)` and friends).
        static func ink(_ opacity: Double) -> Color {
            Color(hex: 0x20_1F_1D, opacity: opacity)
        }

        static let neutral100 = Color(hex: 0xF8_F4_F4)
        static let neutral200 = Color(hex: 0xEA_E7_E7)
        static let neutral300 = Color(hex: 0xD7_D3_D3)
        static let neutral400 = Color(hex: 0xBA_B6_B6)
        static let neutral500 = Color(hex: 0x9B_97_97)
        static let neutral600 = Color(hex: 0x7D_79_79)
        static let neutral700 = Color(hex: 0x60_5D_5D)
        static let neutral800 = Color(hex: 0x44_41_41)
        static let neutral900 = Color(hex: 0x2D_2B_2B)

        static let accent100 = Color(hex: 0xFF_F3_E4)
        static let accent200 = Color(hex: 0xFF_E3_BF)
        static let accent300 = Color(hex: 0xFA_CB_8D)
        static let accent400 = Color(hex: 0xE1_AD_66)
        static let accent500 = Color(hex: 0xC2_8D_41)
        static let accent600 = Color(hex: 0xA0_6F_24)
        static let accent700 = Color(hex: 0x7D_54_11)
        static let accent800 = Color(hex: 0x5A_3B_0A)
        static let accent900 = Color(hex: 0x3A_27_0D)

        static let accent2_100 = Color(hex: 0xFF_F3_E4)
        static let accent2_800 = Color(hex: 0x57_3D_14)
    }

    /// The 9.2px-based scale. Values are deliberately fractional — that is what
    /// the system ships, and rounding them drifts the rhythm.
    enum Space {
        static let s1: CGFloat = 4.6
        static let s2: CGFloat = 9.2
        static let s3: CGFloat = 13.8
        static let s4: CGFloat = 18.4
        static let s6: CGFloat = 27.6
        static let s8: CGFloat = 36.8
    }

    enum Radius {
        static let sm: CGFloat = 2
        static let md: CGFloat = 4
        static let lg: CGFloat = 7
        /// `.tag` uses `calc(var(--radius-md) * 0.75)`.
        static let tag: CGFloat = 3
    }

    /// CSS blur radius is roughly twice SwiftUI's, so each blur is halved here.
    enum Shadow {
        static let smColor = Color(hex: 0x2D_2B_2B, opacity: 0.14)
        static let smRadius: CGFloat = 1
        static let smY: CGFloat = 1

        static let mdColor = Color(hex: 0x2D_2B_2B, opacity: 0.16)
        static let mdRadius: CGFloat = 5
        static let mdY: CGFloat = 3

        static let lgColor = Color(hex: 0x2D_2B_2B, opacity: 0.22)
        static let lgRadius: CGFloat = 16
        static let lgY: CGFloat = 12
    }
}

extension View {
    func elevationSM() -> some View {
        shadow(color: DS.Shadow.smColor, radius: DS.Shadow.smRadius, x: 0, y: DS.Shadow.smY)
    }

    func elevationMD() -> some View {
        shadow(color: DS.Shadow.mdColor, radius: DS.Shadow.mdRadius, x: 0, y: DS.Shadow.mdY)
    }

    func elevationLG() -> some View {
        shadow(color: DS.Shadow.lgColor, radius: DS.Shadow.lgRadius, x: 0, y: DS.Shadow.lgY)
    }
}

/// CSS gradient angles, expressed as SwiftUI unit points.
///
/// CSS measures from "to top" clockwise, and its y axis runs down the screen
/// exactly as `UnitPoint`'s does, so the direction vector carries over directly.
///
/// Colours-only rather than `Gradient.Stop`: SkipSwiftUI keeps `Gradient.Stop`'s
/// initializer internal, so stops can't be constructed on Android. Even spacing
/// via `Gradient(colors:)` is public on both platforms and visually matches our
/// warm two- and three-colour washes closely.
func cssLinearGradient(_ colors: [Color], angle: Double) -> LinearGradient {
    let radians = angle * .pi / 180
    let dx = sin(radians)
    let dy = -cos(radians)
    return LinearGradient(
        gradient: Gradient(colors: colors),
        startPoint: UnitPoint(x: 0.5 - dx / 2, y: 0.5 - dy / 2),
        endPoint: UnitPoint(x: 0.5 + dx / 2, y: 0.5 + dy / 2)
    )
}
