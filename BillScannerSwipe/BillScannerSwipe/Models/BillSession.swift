import Foundation
import SwiftData

@Model
final class BillSession {
    var id: UUID
    var date: Date
    var storeName: String
    @Relationship(deleteRule: .cascade, inverse: \LineItem.session)
    var items: [LineItem]
    @Relationship(deleteRule: .cascade, inverse: \Person.session)
    var people: [Person]

    var totalAmount: Decimal {
        items.reduce(Decimal.zero) { $0 + $1.price }
    }

    var isComplete: Bool {
        items.allSatisfy { $0.assignedTo != nil || $0.isShared }
    }

    init(storeName: String = "", date: Date = .now) {
        self.id = UUID()
        self.date = date
        self.storeName = storeName
        self.items = []
        self.people = []
    }
}
