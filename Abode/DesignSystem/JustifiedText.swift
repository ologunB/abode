import SwiftUI
import UIKit

/// Justified, hyphenated body copy.
///
/// The listing description is set `text-align: justify; hyphens: auto` — the
/// most editorial gesture in the whole design. SwiftUI's `Text` cannot justify,
/// so this drops to a `UILabel` with a paragraph style.
struct JustifiedText: UIViewRepresentable {
    var text: String
    var size: CGFloat = 14
    var lineHeightMultiple: CGFloat = 1.6
    var color: UIColor = UIColor(DS.Colors.ink(0.82))
    /// 0 means no limit.
    var lineLimit: Int = 0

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

        label.attributedText = NSAttributedString(
            string: text,
            attributes: [
                .font: AbodeFonts.uiProse(size),
                .foregroundColor: color,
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
