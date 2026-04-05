import SwiftUI

struct PeopleSetupScreen: View {
    @Bindable var session: BillSession
    @State private var newPersonName = ""
    @State private var nextColorIndex = 0

    var body: some View {
        List {
            Section {
                ForEach(session.people) { person in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color(hex: person.colorHex))
                            .frame(width: 32, height: 32)
                        Text(person.name)
                            .font(.body)
                        Spacer()
                        if session.people.count <= 4, let dir = directionLabel(for: person) {
                            Text(dir)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.secondary.opacity(0.1), in: Capsule())
                        }
                    }
                }
                .onDelete(perform: deletePeople)
            } header: {
                Text("People (\(session.people.count))")
            } footer: {
                if session.people.count <= 4 {
                    Text("Swipe directions are assigned automatically. Long-press an item to mark it as shared.")
                } else {
                    Text("First 4 people get swipe directions. Others use a tap-to-assign picker. Long-press for shared items.")
                }
            }

            Section {
                HStack {
                    TextField("Name", text: $newPersonName)
                        .onSubmit { addPerson() }
                    Button { addPerson() } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                    .disabled(newPersonName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            } header: {
                Text("Add Person")
            }
        }
        .navigationTitle("Who's Splitting?")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink("Start Swiping") {
                    SwipeScreen(session: session)
                }
                .disabled(session.people.count < 2)
            }
        }
        .onAppear {
            nextColorIndex = session.people.count % Color.personPalette.count
        }
    }

    private func addPerson() {
        let name = newPersonName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }

        let colorHex = Color.personPalette[nextColorIndex % Color.personPalette.count]
        let person = Person(name: name, colorHex: colorHex)
        person.session = session
        session.people.append(person)
        nextColorIndex += 1
        newPersonName = ""
    }

    private func deletePeople(at offsets: IndexSet) {
        session.people.remove(atOffsets: offsets)
    }

    private func directionLabel(for person: Person) -> String? {
        guard let index = session.people.firstIndex(where: { $0.id == person.id }) else { return nil }
        let labels = ["← Swipe Left", "Swipe Right →", "↑ Swipe Up", "↓ Swipe Down"]
        return index < labels.count ? labels[index] : nil
    }
}
