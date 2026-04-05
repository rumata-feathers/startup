import XCTest
@testable import BillScannerSwipe

final class SwipeViewModelTests: XCTestCase {

    private func makeSession() -> BillSession {
        let session = BillSession(storeName: "Test Store")

        let item1 = LineItem(name: "Bananas", price: 2.49)
        let item2 = LineItem(name: "Milk", price: 5.99)
        let item3 = LineItem(name: "Bread", price: 3.49)
        item1.session = session
        item2.session = session
        item3.session = session
        session.items = [item1, item2, item3]

        let alice = Person(name: "Alice", colorHex: "#4A90D9")
        let bob = Person(name: "Bob", colorHex: "#E85D75")
        alice.session = session
        bob.session = session
        session.people = [alice, bob]

        return session
    }

    func testInitialState() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        XCTAssertEqual(vm.currentIndex, 0)
        XCTAssertFalse(vm.isComplete)
        XCTAssertEqual(vm.itemsRemaining, 3)
        XCTAssertEqual(vm.progress, 0.0, accuracy: 0.001)
        XCTAssertNotNil(vm.currentItem)
        XCTAssertEqual(vm.currentItem?.name, "Bananas")
    }

    func testDirectionMapFor2People() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        XCTAssertEqual(vm.directionMap[.left]?.name, "Alice")
        XCTAssertEqual(vm.directionMap[.right]?.name, "Bob")
        XCTAssertNil(vm.directionMap[.up])
        XCTAssertNil(vm.directionMap[.down])
        XCTAssertFalse(vm.needsPicker)
    }

    func testAssignLeftSwipe() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.assignCurrent(direction: .left, isSharedMode: false)

        XCTAssertEqual(vm.currentIndex, 1)
        XCTAssertEqual(session.items[0].assignedTo?.name, "Alice")
        XCTAssertFalse(session.items[0].isShared)
        XCTAssertEqual(vm.undoStack.count, 1)
    }

    func testAssignRightSwipe() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.assignCurrent(direction: .right, isSharedMode: false)

        XCTAssertEqual(session.items[0].assignedTo?.name, "Bob")
    }

    func testSharedMode() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.assignCurrent(direction: .left, isSharedMode: true)

        XCTAssertTrue(session.items[0].isShared)
        XCTAssertNil(session.items[0].assignedTo)
    }

    func testUndo() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.assignCurrent(direction: .left, isSharedMode: false)
        XCTAssertEqual(vm.currentIndex, 1)
        XCTAssertEqual(session.items[0].assignedTo?.name, "Alice")

        vm.undo()
        XCTAssertEqual(vm.currentIndex, 0)
        XCTAssertNil(session.items[0].assignedTo)
        XCTAssertFalse(session.items[0].isShared)
        XCTAssertTrue(vm.undoStack.isEmpty)
    }

    func testCompletion() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.assignCurrent(direction: .left, isSharedMode: false)
        vm.assignCurrent(direction: .right, isSharedMode: false)
        vm.assignCurrent(direction: .left, isSharedMode: true)

        XCTAssertTrue(vm.isComplete)
        XCTAssertEqual(vm.itemsRemaining, 0)
        XCTAssertEqual(vm.progress, 1.0, accuracy: 0.001)
    }

    func testUndoAfterCompletion() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.assignCurrent(direction: .left, isSharedMode: false)
        vm.assignCurrent(direction: .right, isSharedMode: false)
        vm.assignCurrent(direction: .left, isSharedMode: false)
        XCTAssertTrue(vm.isComplete)

        vm.undo()
        XCTAssertFalse(vm.isComplete)
        XCTAssertEqual(vm.itemsRemaining, 1)
    }

    func testAssignToSpecificPerson() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)
        let bob = session.people[1]

        vm.assignCurrent(to: bob)

        XCTAssertEqual(session.items[0].assignedTo?.name, "Bob")
        XCTAssertEqual(vm.currentIndex, 1)
    }

    func testMarkCurrentAsShared() {
        let session = makeSession()
        let vm = SwipeViewModel(session: session)

        vm.markCurrentAsShared()

        XCTAssertTrue(session.items[0].isShared)
        XCTAssertNil(session.items[0].assignedTo)
        XCTAssertEqual(vm.currentIndex, 1)
    }

    func testSwipeDirectionDetection() {
        // Right
        XCTAssertEqual(SwipeDirection.from(translation: CGSize(width: 150, height: 10)), .right)
        // Left
        XCTAssertEqual(SwipeDirection.from(translation: CGSize(width: -150, height: 10)), .left)
        // Up
        XCTAssertEqual(SwipeDirection.from(translation: CGSize(width: 10, height: -150)), .up)
        // Down
        XCTAssertEqual(SwipeDirection.from(translation: CGSize(width: 10, height: 150)), .down)
    }

    func testDirectionMapFor4People() {
        let session = makeSession()
        let charlie = Person(name: "Charlie", colorHex: "#50C878")
        let diana = Person(name: "Diana", colorHex: "#F5A623")
        charlie.session = session
        diana.session = session
        session.people.append(contentsOf: [charlie, diana])

        let vm = SwipeViewModel(session: session)

        XCTAssertEqual(vm.directionMap[.left]?.name, "Alice")
        XCTAssertEqual(vm.directionMap[.right]?.name, "Bob")
        XCTAssertEqual(vm.directionMap[.up]?.name, "Charlie")
        XCTAssertEqual(vm.directionMap[.down]?.name, "Diana")
        XCTAssertFalse(vm.needsPicker)
    }

    func testNeedsPickerFor5PlusPeople() {
        let session = makeSession()
        let extras = ["Charlie", "Diana", "Eve"].enumerated().map { i, name in
            let p = Person(name: name, colorHex: Color.personPalette[i + 2])
            p.session = session
            return p
        }
        session.people.append(contentsOf: extras)

        let vm = SwipeViewModel(session: session)

        XCTAssertTrue(vm.needsPicker)
        XCTAssertEqual(vm.pickerOnlyPeople.count, 1)
        XCTAssertEqual(vm.pickerOnlyPeople.first?.name, "Eve")
    }
}
