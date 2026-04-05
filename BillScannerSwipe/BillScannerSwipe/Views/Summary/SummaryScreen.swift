import SwiftUI

struct SummaryScreen: View {
    @Bindable var session: BillSession
    @State private var viewModel: SummaryViewModel
    @State private var showShareSheet = false

    init(session: BillSession) {
        self.session = session
        self._viewModel = State(initialValue: SummaryViewModel(session: session))
    }

    var body: some View {
        List {
            // Per-person sections
            ForEach(viewModel.personSummaries) { summary in
                Section {
                    ForEach(summary.items, id: \.name) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text(Currency.format(item.price))
                                .monospacedDigit()
                        }
                    }

                    if summary.sharedPortion > 0 {
                        HStack {
                            Label("Shared portion", systemImage: "person.2")
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(Currency.format(summary.sharedPortion))
                                .monospacedDigit()
                                .foregroundStyle(.secondary)
                        }
                    }

                    HStack {
                        Text("Total")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(Currency.format(summary.total))
                            .fontWeight(.bold)
                            .monospacedDigit()
                    }
                } header: {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color(hex: summary.colorHex))
                            .frame(width: 12, height: 12)
                        Text(summary.name)
                    }
                }
            }

            // Shared items section
            if !viewModel.sharedItems.isEmpty {
                Section("Shared Items") {
                    ForEach(viewModel.sharedItems, id: \.name) { item in
                        HStack {
                            Text(item.name)
                            Spacer()
                            Text(Currency.format(item.price))
                                .monospacedDigit()
                        }
                    }
                    HStack {
                        Text("Shared Total")
                            .fontWeight(.semibold)
                        Spacer()
                        Text(Currency.format(viewModel.sharedTotal))
                            .fontWeight(.bold)
                            .monospacedDigit()
                    }
                    Text("Split equally: \(Currency.format(viewModel.sharedTotal / Decimal(session.people.count))) each")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // Grand total
            Section {
                HStack {
                    Text("Grand Total")
                        .font(.title3)
                        .fontWeight(.bold)
                    Spacer()
                    Text(Currency.format(viewModel.grandTotal))
                        .font(.title3)
                        .fontWeight(.bold)
                        .monospacedDigit()
                }
            }
        }
        .navigationTitle("Summary")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: viewModel.shareText()) {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
    }
}
