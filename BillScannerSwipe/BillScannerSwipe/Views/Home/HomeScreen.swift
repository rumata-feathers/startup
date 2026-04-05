import SwiftUI
import SwiftData

struct HomeScreen: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \BillSession.date, order: .reverse) private var sessions: [BillSession]
    @State private var showScanner = false
    @State private var scannerVM = ScannerViewModel()
    @State private var activeSession: BillSession?

    var body: some View {
        Group {
            if sessions.isEmpty {
                emptyState
            } else {
                sessionList
            }
        }
        .navigationTitle("Bill Splitter")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    startNewScan()
                } label: {
                    Label("Scan Bill", systemImage: "doc.viewfinder")
                }
            }
        }
        .sheet(isPresented: $showScanner) {
            CameraScanScreen(scannedImages: $scannerVM.scannedImages)
        }
        .onChange(of: scannerVM.scannedImages) {
            if !scannerVM.scannedImages.isEmpty {
                processScannedImages()
            }
        }
        .navigationDestination(item: $activeSession) { session in
            ReviewItemsScreen(session: session)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "doc.viewfinder")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
            Text("No Bills Yet")
                .font(.title2.bold())
            Text("Scan a receipt to get started.\nSwipe items to split the bill.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button {
                startNewScan()
            } label: {
                Label("Scan Your First Bill", systemImage: "camera")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Spacer()
        }
        .padding()
    }

    // MARK: - Session List

    private var sessionList: some View {
        List {
            ForEach(sessions) { session in
                NavigationLink {
                    sessionDestination(for: session)
                } label: {
                    sessionRow(session)
                }
            }
            .onDelete(perform: deleteSessions)
        }
    }

    private func sessionRow(_ session: BillSession) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session.storeName.isEmpty ? "Receipt" : session.storeName)
                    .font(.headline)
                Spacer()
                Text(Currency.format(session.totalAmount))
                    .font(.subheadline.monospacedDigit())
                    .fontWeight(.semibold)
            }
            HStack {
                Text(session.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "person.2")
                    Text("\(session.people.count)")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                Text("·")
                    .foregroundStyle(.secondary)
                HStack(spacing: 4) {
                    Image(systemName: "list.bullet")
                    Text("\(session.items.count) items")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            // Person color dots
            if !session.people.isEmpty {
                HStack(spacing: 4) {
                    ForEach(session.people.prefix(6)) { person in
                        Circle()
                            .fill(Color(hex: person.colorHex))
                            .frame(width: 8, height: 8)
                    }
                    if session.people.count > 6 {
                        Text("+\(session.people.count - 6)")
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func sessionDestination(for session: BillSession) -> some View {
        if session.isComplete {
            SummaryScreen(session: session)
        } else if session.people.count >= 2 {
            SwipeScreen(session: session)
        } else if !session.items.isEmpty {
            ReviewItemsScreen(session: session)
        } else {
            ReviewItemsScreen(session: session)
        }
    }

    // MARK: - Actions

    private func startNewScan() {
        scannerVM = ScannerViewModel()
        showScanner = true
    }

    private func processScannedImages() {
        let session = BillSession()
        modelContext.insert(session)

        Task {
            await scannerVM.processScannedImages()
            let items = scannerVM.createLineItems()
            for item in items {
                item.session = session
                session.items.append(item)
            }
            activeSession = session
        }
    }

    private func deleteSessions(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(sessions[index])
        }
    }
}
