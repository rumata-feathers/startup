import Foundation
import SwiftData

@Model
final class LineItem {
    var id: UUID
    var name: String
    var price: Decimal
    var quantity: Int
    var isShared: Bool
    var assignedTo: Person?
    var session: BillSession?

    init(name: String, price: Decimal, quantity: Int = 1) {
        self.id = UUID()
        self.name = name
        self.price = price
        self.quantity = quantity
        self.isShared = false
        self.assignedTo = nil
    }
}
