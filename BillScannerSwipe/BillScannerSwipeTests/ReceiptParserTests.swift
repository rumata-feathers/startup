import XCTest
@testable import BillScannerSwipe

final class ReceiptParserTests: XCTestCase {

    func testBasicItemParsing() {
        let lines = [
            "Bananas         $2.49",
            "Whole Milk      $5.99",
            "Bread           $3.49",
        ]

        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 3)
        XCTAssertEqual(items[0].name, "Bananas")
        XCTAssertEqual(items[0].price, Decimal(string: "2.49"))
        XCTAssertEqual(items[1].name, "Whole Milk")
        XCTAssertEqual(items[1].price, Decimal(string: "5.99"))
        XCTAssertEqual(items[2].name, "Bread")
        XCTAssertEqual(items[2].price, Decimal(string: "3.49"))
    }

    func testPriceWithoutDollarSign() {
        let lines = ["Chicken Breast   3.99"]
        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "Chicken Breast")
        XCTAssertEqual(items[0].price, Decimal(string: "3.99"))
    }

    func testQuantityPrefix() {
        let lines = ["2 x Milk        $7.98"]
        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "Milk")
        XCTAssertEqual(items[0].quantity, 2)
        XCTAssertEqual(items[0].price, Decimal(string: "7.98"))
    }

    func testQuantityWithAtSymbol() {
        let lines = ["3@1.50 Apples   $4.50"]
        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].quantity, 3)
    }

    func testExcludesSubtotalAndTax() {
        let lines = [
            "Bananas         $2.49",
            "SUBTOTAL        $2.49",
            "TAX             $0.20",
            "TOTAL           $2.69",
            "VISA            $2.69",
            "Thank you!",
        ]

        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "Bananas")
    }

    func testExcludesStoreInfoLines() {
        let lines = [
            "Store #1234",
            "Date: 01/15/2026",
            "Cashier: Bob",
            "Bananas         $2.49",
        ]

        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items[0].name, "Bananas")
    }

    func testEmptyLines() {
        let lines = ["", "  ", ""]
        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 0)
    }

    func testLineWithNoPriceIgnored() {
        let lines = ["Welcome to Store", "Bananas $2.49"]
        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
    }

    func testTrailingSeparatorsStripped() {
        let lines = ["Bananas.......  $2.49"]
        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 1)
        XCTAssertFalse(items[0].name.hasSuffix("."))
    }

    func testMultipleItemsFullReceipt() {
        let lines = [
            "GROCERY MART",
            "123 Main St",
            "Date: 04/05/2026",
            "",
            "ORG BANANAS      $2.49",
            "2 x MILK 2%      $7.98",
            "SOURDOUGH BREAD  $4.99",
            "CHICKEN THIGHS   $8.49",
            "CHEDDAR CHEESE   $5.99",
            "",
            "SUBTOTAL         $29.94",
            "TAX              $2.39",
            "TOTAL            $32.33",
            "VISA ****1234    $32.33",
            "THANK YOU",
        ]

        let items = ReceiptParser.parse(lines: lines)
        XCTAssertEqual(items.count, 5)
        XCTAssertEqual(items[1].quantity, 2)
        XCTAssertEqual(items[1].name, "MILK 2%")
    }
}
