import SwiftUI

extension Color {
    /// Creates a Color from a hex string like "#FF5733" or "FF5733".
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255.0
            g = Double((int >> 8) & 0xFF) / 255.0
            b = Double(int & 0xFF) / 255.0
        default:
            r = 1; g = 1; b = 1
        }
        self.init(red: r, green: g, blue: b)
    }

    /// A palette of distinct, accessible colors for assigning to people.
    static let personPalette: [String] = [
        "#4A90D9", // Blue
        "#E85D75", // Rose
        "#50C878", // Emerald
        "#F5A623", // Amber
        "#9B59B6", // Purple
        "#1ABC9C", // Teal
        "#E67E22", // Orange
        "#3498DB", // Sky
        "#E74C3C", // Red
        "#2ECC71", // Green
    ]
}
