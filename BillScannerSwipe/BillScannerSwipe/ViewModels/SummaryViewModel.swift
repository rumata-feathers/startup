import Foundation

struct PersonSummary: Identifiable {
    let id: UUID
    let name: String
    let colorHex: String
    let items: [(name: String, price: Decimal)]
    let personalSubtotal: Decimal
    let sharedPortion: Decimal

    var total: Decimal {
        personalSubtotal + sharedPortion
    }
}

@Observable
final class SummaryViewModel {
    var session: BillSession
    var personSummaries: [PersonSummary] = []
    var sharedItems: [(name: String, price: Decimal)] = []
    var sharedTotal: Decimal = .zero
    var grandTotal: Decimal = .zero

    init(session: BillSession) {
        self.session = session
        calculate()
    }

    func calculate() {
        let people = session.people
        let items = session.items

        // Shared items
        let shared = items.filter { $0.isShared }
        sharedItems = shared.map { ($0.name, $0.price) }
        sharedTotal = shared.reduce(Decimal.zero) { $0 + $1.price }
        let sharedPerPerson = people.isEmpty ? .zero : sharedTotal / Decimal(people.count)

        // Per-person summaries
        personSummaries = people.map { person in
            let assigned = items.filter { $0.assignedTo?.id == person.id }
            let personalSubtotal = assigned.reduce(Decimal.zero) { $0 + $1.price }

            return PersonSummary(
                id: person.id,
                name: person.name,
                colorHex: person.colorHex,
                items: assigned.map { ($0.name, $0.price) },
                personalSubtotal: personalSubtotal,
                sharedPortion: sharedPerPerson
            )
        }

        grandTotal = items.reduce(Decimal.zero) { $0 + $1.price }
    }

    /// Generates a shareable text summary.
    func shareText() -> String {
        var text = "Bill Split Summary\n"
        text += "==================\n\n"

        for summary in personSummaries {
            text += "\(summary.name):\n"
            for item in summary.items {
                text += "  \(item.name): \(Currency.format(item.price))\n"
            }
            if summary.sharedPortion > 0 {
                text += "  Shared items portion: \(Currency.format(summary.sharedPortion))\n"
            }
            text += "  TOTAL: \(Currency.format(summary.total))\n\n"
        }

        if !sharedItems.isEmpty {
            text += "Shared Items:\n"
            for item in sharedItems {
                text += "  \(item.name): \(Currency.format(item.price))\n"
            }
            text += "\n"
        }

        text += "Grand Total: \(Currency.format(grandTotal))\n"
        return text
    }
}
