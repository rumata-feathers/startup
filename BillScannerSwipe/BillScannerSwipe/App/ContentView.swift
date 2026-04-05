import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            HomeScreen()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: BillSession.self, inMemory: true)
}
