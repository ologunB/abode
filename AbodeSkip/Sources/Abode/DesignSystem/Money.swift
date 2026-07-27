import Foundation

/// Currency formatting pinned to en_US.
///
/// `.currency(code: "USD")` renders as "US$4,200" on a device whose region is
/// not the United States, which is correct behaviour and wrong for this design —
/// every price in it is a bare dollar sign.
extension Int {
    var usd: String {
        Self.usdFormatter.string(from: NSNumber(value: self)) ?? "$\(self)"
    }

    private static let usdFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.locale = Locale(identifier: "en_US")
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        return formatter
    }()
}
