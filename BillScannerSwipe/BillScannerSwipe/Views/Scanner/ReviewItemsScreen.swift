import SwiftUI

struct ReviewItemsScreen: View {
    @Bindable var session: BillSession
    @State private var editingItems: [EditableItem]
    @State private var showAddItem = false
    @State private var newItemName = ""
    @State private var newItemPrice = ""

    init(session: BillSession) {
        self.session = session
        self._editingItems = State(initialValue: session.items.map {
            EditableItem(id: $0.id, name: $0.name, price: $0.price, quantity: $0.quantity)
        })
    }

    var body: some View {
        List {
            Section {
                ForEach($editingItems) { $item in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            TextField("Item name", text: $item.name)
                                .font(.body)
                            if item.quantity > 1 {
                                Text("Qty: \(item.quantity)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        TextField("Price", text: $item.priceText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                            .font(.body.monospacedDigit())
                    }
                }
                .onDelete(perform: deleteItems)
            } header: {
                Text("\(editingItems.count) items found")
            }

            Section {
                Button {
                    showAddItem = true
                } label: {
                    Label("Add Item Manually", systemImage: "plus.circle")
                }
            }
        }
        .navigationTitle("Review Items")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink("Next") {
                    PeopleSetupScreen(session: session)
                }
                .disabled(editingItems.isEmpty)
            }
        }
        .alert("Add Item", isPresented: $showAddItem) {
            TextField("Item name", text: $newItemName)
            TextField("Price", text: $newItemPrice)
                .keyboardType(.decimalPad)
            Button("Add") { addItem() }
            Button("Cancel", role: .cancel) {}
        }
        .onChange(of: editingItems) {
            syncToSession()
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        editingItems.remove(atOffsets: offsets)
        syncToSession()
    }

    private func addItem() {
        guard !newItemName.isEmpty,
              let price = Decimal(string: newItemPrice),
              price > 0 else { return }

        let item = EditableItem(id: UUID(), name: newItemName, price: price, quantity: 1)
        editingItems.append(item)
        newItemName = ""
        newItemPrice = ""
        syncToSession()
    }

    private func syncToSession() {
        session.items = editingItems.map { editable in
            LineItem(name: editable.name, price: editable.price, quantity: editable.quantity)
        }
    }
}

struct EditableItem: Identifiable {
    let id: UUID
    var name: String
    var price: Decimal
    var quantity: Int

    var priceText: String {
        get { "\(price)" }
        set { price = Decimal(string: newValue) ?? price }
    }
}
