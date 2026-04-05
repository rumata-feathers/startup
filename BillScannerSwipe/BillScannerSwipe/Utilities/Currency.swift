import Foundation

enum Currency {
    private static let formatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale.current
        return f
    }()

    /// Formats a Decimal as a currency string (e.g., "$12.49").
    static func format(_ amount: Decimal) -> String {
        formatter.string(from: amount as NSDecimalNumber) ?? "$0.00"
    }
}
