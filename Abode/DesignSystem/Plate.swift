import SwiftUI

/// An arched sash window, drawn in a normalised 0…1 box.
///
/// This is the motif the design uses to stand in for photography — the arch
/// with its centre mullion and stacked transoms appears on the welcome plate,
/// the featured card and the listing hero.
struct ArchWindow: Shape {
    /// Horizontal inset of the jambs, as a fraction of the width.
    var inset: CGFloat = 0.22
    /// Where the arc springs from, as a fraction of the height.
    var springLine: CGFloat = 0.40
    /// Transom heights, as fractions of the height.
    var transoms: [CGFloat] = [0.52, 0.70, 0.86]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let x0 = rect.minX + rect.width * inset
        let x1 = rect.maxX - rect.width * inset
        let spring = rect.minY + rect.height * springLine
        let radius = (x1 - x0) / 2
        let centre = CGPoint(x: (x0 + x1) / 2, y: spring)

        // Jambs and arch, as one continuous stroke.
        path.move(to: CGPoint(x: x0, y: rect.maxY))
        path.addLine(to: CGPoint(x: x0, y: spring))
        // 180° → 360° sweeps over the top in SwiftUI's y-down space.
        path.addArc(
            center: centre,
            radius: radius,
            startAngle: .degrees(180),
            endAngle: .degrees(360),
            clockwise: false
        )
        path.addLine(to: CGPoint(x: x1, y: rect.maxY))

        // Centre mullion, from the crown of the arch down.
        path.move(to: CGPoint(x: centre.x, y: spring - radius))
        path.addLine(to: CGPoint(x: centre.x, y: rect.maxY))

        for transom in transoms {
            let y = rect.minY + rect.height * transom
            path.move(to: CGPoint(x: x0, y: y))
            path.addLine(to: CGPoint(x: x1, y: y))
        }
        return path
    }
}

/// A plain casement grid — the gallery's alternate plate motif.
struct GridWindow: Shape {
    var inset: CGFloat = 0.20
    var top: CGFloat = 0.28
    var bottom: CGFloat = 0.82

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let x0 = rect.minX + rect.width * inset
        let x1 = rect.maxX - rect.width * inset
        let y0 = rect.minY + rect.height * top
        let y1 = rect.minY + rect.height * bottom

        path.addRect(CGRect(x: x0, y: y0, width: x1 - x0, height: y1 - y0))
        path.move(to: CGPoint(x: (x0 + x1) / 2, y: y0))
        path.addLine(to: CGPoint(x: (x0 + x1) / 2, y: y1))
        path.move(to: CGPoint(x: x0, y: (y0 + y1) / 2))
        path.addLine(to: CGPoint(x: x1, y: (y0 + y1) / 2))
        return path
    }
}

/// The stand-in "photograph": a warm gradient with an architectural line
/// drawing laid over it. Real imagery would replace this wholesale.
///
/// The motif is drawn into a fixed-aspect box scaled to *cover* the plate and
/// centred — the design's `preserveAspectRatio="xMidYMid slice"`. Stretching it
/// to fit instead throws the arch's radius out of proportion with its spring
/// line, which pushes the crown off the top of wide plates.
struct PlateImage: View {
    var gradient: PlateGradient
    var motif: Motif = .none
    var strokeOpacity: Double = 0.5

    enum Motif: Hashable {
        /// Arched sash. Each case carries the design's own `viewBox` aspect and
        /// geometry for that plate.
        case archTall      // 1a — welcome plate, viewBox 100×100
        case archWide      // 1b — featured card, viewBox 100×60
        case archHero      // 1e — listing hero, viewBox 100×80
        case grid          // 1f — gallery, viewBox 100×85
        case none

        var viewBox: CGSize {
            switch self {
            case .archTall: CGSize(width: 100, height: 100)
            case .archWide: CGSize(width: 100, height: 60)
            case .archHero: CGSize(width: 100, height: 80)
            case .grid: CGSize(width: 100, height: 85)
            case .none: CGSize(width: 100, height: 100)
            }
        }

        @ViewBuilder
        func shape(lineWidth: CGFloat) -> some View {
            switch self {
            case .archTall:
                ArchWindow(inset: 0.22, springLine: 0.40, transoms: [0.52, 0.70, 0.86])
                    .stroke(Color(hex: 0x6B_4F_2A), lineWidth: lineWidth)
            case .archWide:
                ArchWindow(inset: 0.30, springLine: 0.4333, transoms: [0.5667, 0.7833])
                    .stroke(Color(hex: 0x6B_4F_2A), lineWidth: lineWidth)
            case .archHero:
                ArchWindow(inset: 0.26, springLine: 0.40, transoms: [0.525, 0.725])
                    .stroke(Color(hex: 0x6B_4F_2A), lineWidth: lineWidth)
            case .grid:
                GridWindow(inset: 0.20, top: 0.2824, bottom: 0.8235)
                    .stroke(Color(hex: 0x6B_4F_2A), lineWidth: lineWidth)
            case .none:
                Color.clear
            }
        }
    }

    var body: some View {
        cssLinearGradient(gradient.stops, angle: gradient.angle)
            .overlay {
                if motif != .none {
                    GeometryReader { geometry in
                        let box = motif.viewBox
                        let scale = max(
                            geometry.size.width / box.width,
                            geometry.size.height / box.height
                        )
                        motif.shape(lineWidth: max(0.5, 0.55 * scale))
                            .opacity(strokeOpacity)
                            .frame(width: box.width * scale, height: box.height * scale)
                            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                    }
                    .clipped()
                }
            }
    }
}

/// The `.plate` class: a photograph matted in a wide surface-coloured border
/// with a hairline rule around the outside, like a plate tipped into a book.
struct Plate<Content: View>: View {
    var cornerRadius: CGFloat = DS.Radius.md
    var matWidth: CGFloat = 6
    var matColor: Color = DS.Colors.surface
    var ruleColor: Color = DS.Colors.divider
    @ViewBuilder var content: Content

    var body: some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: max(0, cornerRadius - matWidth / 2)))
            .padding(matWidth)
            .background(matColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(ruleColor, lineWidth: 1)
            }
    }
}

/// Convenience for the common case — a plate wrapping a generated image.
///
/// Defaults to no motif: in the design only the large plates carry the line
/// drawing, and the thumbnails are plain gradient washes.
struct ListingPlate: View {
    var gradient: PlateGradient
    var motif: PlateImage.Motif = .none
    var cornerRadius: CGFloat = DS.Radius.md
    var matWidth: CGFloat = 6
    var matColor: Color = DS.Colors.surface
    var ruleColor: Color = DS.Colors.divider

    var body: some View {
        Plate(
            cornerRadius: cornerRadius,
            matWidth: matWidth,
            matColor: matColor,
            ruleColor: ruleColor
        ) {
            PlateImage(gradient: gradient, motif: motif)
        }
    }
}

/// A warm gradient wash standing in for a photograph.
struct PlateGradient: Hashable {
    var stops: [Gradient.Stop]
    var angle: Double

    init(_ colors: [UInt32], angle: Double = 150) {
        self.angle = angle
        if colors.count == 1 {
            stops = [
                .init(color: Color(hex: colors[0]), location: 0),
                .init(color: Color(hex: colors[0]), location: 1),
            ]
        } else {
            stops = colors.enumerated().map { index, hex in
                .init(
                    color: Color(hex: hex),
                    location: CGFloat(index) / CGFloat(colors.count - 1)
                )
            }
        }
    }

    /// Three-stop form where the middle stop sits off-centre, as several of the
    /// hero plates do (`…, #c9b184 55%, …`).
    init(_ colors: [UInt32], midpoint: CGFloat, angle: Double = 160) {
        self.angle = angle
        stops = [
            .init(color: Color(hex: colors[0]), location: 0),
            .init(color: Color(hex: colors[1]), location: midpoint),
            .init(color: Color(hex: colors[2]), location: 1),
        ]
    }
}
