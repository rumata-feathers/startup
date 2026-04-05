import SwiftUI
import SwiftData

@main
struct BillScannerSwipeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: BillSession.self)
    }
}
