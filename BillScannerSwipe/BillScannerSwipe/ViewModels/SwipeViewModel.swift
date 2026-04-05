import SwiftUI

/// Represents the result of a swipe action.
struct SwipeAction {
    let item: LineItem
    let assignment: SwipeAssignment
}

enum SwipeAssignment: Equatable {
    case person(Person)
    case shared

    static func == (lhs: SwipeAssignment, rhs: SwipeAssignment) -> Bool {
        switch (lhs, rhs) {
        case (.shared, .shared):
            return true
        case (.person(let a), .person(let b)):
            return a.id == b.id
        default:
            return false
        }
    }
}

enum SwipeDirection {
    case left, right, up, down

    /// Determines direction from a drag translation.
    static func from(translation: CGSize) -> SwipeDirection {
        let absX = abs(translation.width)
        let absY = abs(translation.height)

        if absX > absY {
            return translation.width > 0 ? .right : .left
        } else {
            return translation.height > 0 ? .down : .up
        }
    }
}

@Observable
final class SwipeViewModel {
    var session: BillSession
    var currentIndex = 0
    var undoStack: [SwipeAction] = []
    var isComplete = false

    /// Maps swipe directions to people. Configured during setup.
    var directionMap: [SwipeDirection: Person] = [:]

    /// Items not yet assigned.
    var remainingItems: [LineItem] {
        Array(session.items.dropFirst(currentIndex))
    }

    var currentItem: LineItem? {
        guard currentIndex < session.items.count else { return nil }
        return session.items[currentIndex]
    }

    var progress: Double {
        guard !session.items.isEmpty else { return 1.0 }
        return Double(currentIndex) / Double(session.items.count)
    }

    var itemsRemaining: Int {
        max(0, session.items.count - currentIndex)
    }

    init(session: BillSession) {
        self.session = session
        configureDirectionMap()
    }

    /// Assigns directions to people based on count.
    /// 2 people: left/right. 3: left/right/up. 4: left/right/up/down.
    /// 5+: left/right for first two, others use picker (handled in view).
    func configureDirectionMap() {
        directionMap.removeAll()
        let people = session.people
        let directions: [SwipeDirection] = [.left, .right, .up, .down]

        for (index, person) in people.prefix(4).enumerated() {
            directionMap[directions[index]] = person
        }
    }

    /// Whether we need a picker for 5+ people (no direct swipe direction).
    var needsPicker: Bool {
        session.people.count > 4
    }

    /// People who don't have a swipe direction assigned (5+ scenario).
    var pickerOnlyPeople: [Person] {
        let mapped = Set(directionMap.values.map(\.id))
        return session.people.filter { !mapped.contains($0.id) }
    }

    /// Assigns the current item to a person via swipe.
    func assignCurrent(direction: SwipeDirection, isSharedMode: Bool) {
        guard let item = currentItem else { return }

        if isSharedMode {
            item.isShared = true
            item.assignedTo = nil
            undoStack.append(SwipeAction(item: item, assignment: .shared))
        } else if let person = directionMap[direction] {
            item.assignedTo = person
            item.isShared = false
            undoStack.append(SwipeAction(item: item, assignment: .person(person)))
        } else {
            return
        }

        currentIndex += 1
        if currentIndex >= session.items.count {
            isComplete = true
        }
    }

    /// Assigns the current item to a specific person (for picker mode).
    func assignCurrent(to person: Person) {
        guard let item = currentItem else { return }
        item.assignedTo = person
        item.isShared = false
        undoStack.append(SwipeAction(item: item, assignment: .person(person)))
        currentIndex += 1
        if currentIndex >= session.items.count {
            isComplete = true
        }
    }

    /// Marks the current item as shared.
    func markCurrentAsShared() {
        guard let item = currentItem else { return }
        item.isShared = true
        item.assignedTo = nil
        undoStack.append(SwipeAction(item: item, assignment: .shared))
        currentIndex += 1
        if currentIndex >= session.items.count {
            isComplete = true
        }
    }

    /// Undoes the last assignment.
    func undo() {
        guard let last = undoStack.popLast() else { return }
        last.item.assignedTo = nil
        last.item.isShared = false
        currentIndex = max(0, currentIndex - 1)
        isComplete = false
    }

    /// Returns the person name for a given direction, for display.
    func personName(for direction: SwipeDirection) -> String? {
        directionMap[direction]?.name
    }

    func personColor(for direction: SwipeDirection) -> Color {
        guard let person = directionMap[direction] else { return .gray }
        return Color(hex: person.colorHex)
    }
}
