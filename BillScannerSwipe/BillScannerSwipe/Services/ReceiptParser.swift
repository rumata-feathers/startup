import Foundation

struct ParsedItem {
    let name: String
    let price: Decimal
    let quantity: Int
}

struct ReceiptParser {
    /// Lines to exclude from results (totals, payment info, etc.)
    private static let excludePatterns: [String] = [
        "subtotal", "sub total", "sub-total",
        "total", "grand total",
        "tax", "gst", "hst", "pst",
        "change", "cash", "credit", "debit",
        "visa", "mastercard", "amex", "american express",
        "thank you", "thanks",
        "welcome", "store #", "receipt",
        "date:", "time:", "phone:", "tel:",
        "address", "cashier",
    ]

    /// Parses OCR text lines into structured line items.
    static func parse(lines: [String]) -> [ParsedItem] {
        var items: [ParsedItem] = []

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty else { continue }

            // Skip excluded lines
            let lower = trimmed.lowercased()
            if excludePatterns.contains(where: { lower.contains($0) }) {
                continue
            }

            // Try to extract item with price
            if let item = parseLineItem(trimmed) {
                items.append(item)
            }
        }

        return items
    }

    /// Attempts to parse a single line into a name + price.
    /// Supports formats like:
    ///   "Bananas         $2.49"
    ///   "2 x Milk        $7.98"
    ///   "CHICKEN BREAST   3.99"
    ///   "Apples 2@1.50   $3.00"
    private static func parseLineItem(_ line: String) -> ParsedItem? {
        // Pattern: optional quantity prefix, item name, then price at end
        // Price pattern: optional $ sign, digits, dot, 2 digits
        let pricePattern = #"\$?\s*(\d+\.\d{2})\s*$"#

        guard let priceRange = line.range(of: pricePattern, options: .regularExpression) else {
            return nil
        }

        let priceString = line[priceRange]
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "$", with: "")
            .trimmingCharacters(in: .whitespaces)

        guard let price = Decimal(string: priceString), price > 0 else {
            return nil
        }

        var namepart = String(line[line.startIndex..<priceRange.lowerBound])
            .trimmingCharacters(in: .whitespaces)

        // Check for quantity prefix: "2 x Item" or "2x Item"
        var quantity = 1
        let qtyPattern = #"^(\d+)\s*[xX@]\s*"#
        if let qtyRange = namepart.range(of: qtyPattern, options: .regularExpression) {
            let qtyString = namepart[qtyRange]
                .trimmingCharacters(in: .whitespaces)
                .components(separatedBy: CharacterSet.letters.union(.whitespaces))
                .first ?? "1"
            quantity = Int(qtyString) ?? 1
            namepart = String(namepart[qtyRange.upperBound...])
                .trimmingCharacters(in: .whitespaces)
        }

        // Clean up name: remove trailing dots, dashes used as separators
        let cleanName = namepart
            .replacingOccurrences(of: #"[.\-_]+$"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)

        guard !cleanName.isEmpty else { return nil }

        return ParsedItem(name: cleanName, price: price, quantity: quantity)
    }
}
