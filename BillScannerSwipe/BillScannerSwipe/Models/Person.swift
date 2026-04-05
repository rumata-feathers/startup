import Foundation
import SwiftData

@Model
final class Person {
    var id: UUID
    var name: String
    var colorHex: String
    var session: BillSession?

    var assignedItems: [LineItem] {
        session?.items.filter { $0.assignedTo == self } ?? []
    }

    var subtotal: Decimal {
        assignedItems.reduce(Decimal.zero) { $0 + $1.price }
    }

    init(name: String, colorHex: String) {
        self.id = UUID()
        self.name = name
        self.colorHex = colorHex
    }
}
