import SwiftUI
#if os(iOS)
import UIKit
#endif

/// Justified, hyphenated body copy.
///
/// The iOS version drops to a `UILabel` for true justification + hyphenation.
/// Android has no UIKit, so there it's a plain `Text` with the same size and
/// line spacing (leading-aligned — SwiftUI/Compose can't justify text). The one
/// call site is the listing description.
struct JustifiedText: View {
    var text: String
    var size: CGFloat = 14
    var lineHeightMultiple: CGFloat = 1.6
    /// 0 means no limit.
    var lineLimit: Int = 0

    var body: some View {
        #if os(iOS)
        JustifiedUILabel(text: text, size: size, lineHeightMultiple: lineHeightMultiple, lineLimit: lineLimit)
        #else
        Text(text)
            .font(.prose(size))
            .lineSpacing(size * (lineHeightMultiple - 1))
            .foregroundStyle(DS.Colors.ink(0.82))
            .lineLimit(lineLimit == 0 ? nil : lineLimit)
            .fixedSize(horizontal: false, vertical: true)
        #endif
    }
}

#if os(iOS)
private struct JustifiedUILabel: UIViewRepresentable {
    var text: String
    var size: CGFloat
    var lineHeightMultiple: CGFloat
    var lineLimit: Int

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.lineBreakMode = .byTruncatingTail
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.setContentHuggingPriority(.required, for: .vertical)
        return label
    }

    func updateUIView(_ label: UILabel, context: Context) {
        label.numberOfLines = lineLimit
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .justified
        paragraph.lineHeightMultiple = lineHeightMultiple
        paragraph.hyphenationFactor = 1

        let font = UIFont(name: AbodeFonts.prose, size: size)
            ?? UIFont(descriptor: UIFont.systemFont(ofSize: size).fontDescriptor.withDesign(.serif)
                ?? UIFont.systemFont(ofSize: size).fontDescriptor, size: size)

        label.attributedText = NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: UIColor(DS.Colors.ink(0.82)),
                .paragraphStyle: paragraph,
            ]
        )
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView label: UILabel, context: Context) -> CGSize? {
        let width = proposal.width ?? UIScreen.main.bounds.width
        label.numberOfLines = lineLimit
        let fitted = label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: width, height: ceil(fitted.height))
    }
}
#endif
