import SwiftUI
import VisionKit

@Observable
final class ScannerViewModel {
    var scannedImages: [UIImage] = []
    var parsedItems: [ParsedItem] = []
    var isProcessing = false
    var errorMessage: String?

    private let ocrService = OCRService()

    /// Processes scanned images through OCR and parses line items.
    func processScannedImages() async {
        isProcessing = true
        errorMessage = nil
        var allLines: [String] = []

        do {
            for image in scannedImages {
                let lines = try await ocrService.recognizeText(in: image)
                allLines.append(contentsOf: lines)
            }
            parsedItems = ReceiptParser.parse(lines: allLines)
            if parsedItems.isEmpty {
                errorMessage = "No items found. Try scanning again or add items manually."
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isProcessing = false
    }

    /// Converts parsed items to LineItem model objects.
    func createLineItems() -> [LineItem] {
        parsedItems.map { parsed in
            LineItem(name: parsed.name, price: parsed.price, quantity: parsed.quantity)
        }
    }
}
