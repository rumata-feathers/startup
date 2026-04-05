import SwiftUI

struct SwipeScreen: View {
    @Bindable var session: BillSession
    @State private var viewModel: SwipeViewModel
    @State private var dragOffset: CGSize = .zero
    @State private var isSharedMode = false
    @State private var showPersonPicker = false
    @State private var cardRotation: Double = 0

    private let swipeThreshold: CGFloat = 120

    init(session: BillSession) {
        self.session = session
        self._viewModel = State(initialValue: SwipeViewModel(session: session))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            progressHeader

            if viewModel.isComplete {
                completionView
            } else {
                // Direction labels legend
                directionLegend
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Card stack
                Spacer()
                cardStack
                Spacer()

                // Bottom controls
                bottomControls
            }
        }
        .navigationTitle("Split Items")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPersonPicker) {
            personPickerSheet
        }
    }

    // MARK: - Progress Header

    private var progressHeader: some View {
        VStack(spacing: 4) {
            ProgressView(value: viewModel.progress)
                .tint(.blue)
            Text("\(viewModel.itemsRemaining) items remaining")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    // MARK: - Direction Legend

    private var directionLegend: some View {
        HStack(spacing: 8) {
            ForEach(Array(viewModel.directionMap.sorted(by: { lhs, rhs in
                directionOrder(lhs.key) < directionOrder(rhs.key)
            })), id: \.value.id) { direction, person in
                HStack(spacing: 4) {
                    Text(directionArrow(direction))
                    Text(person.name)
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .foregroundStyle(Color(hex: person.colorHex))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(hex: person.colorHex).opacity(0.1), in: Capsule())
            }
            if viewModel.needsPicker {
                Image(systemName: "ellipsis.circle")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Card Stack

    private var cardStack: some View {
        ZStack {
            // Show up to 3 cards
            ForEach(Array(viewModel.remainingItems.prefix(3).enumerated().reversed()), id: \.element.id) { index, item in
                let isTop = index == 0

                CardView(item: item, isTop: isTop, isSharedMode: isTop && isSharedMode)
                    .padding(.horizontal, 24)
                    .offset(isTop ? dragOffset : .zero)
                    .rotationEffect(isTop ? .degrees(cardRotation) : .zero)
                    .scaleEffect(isTop ? 1.0 : 1.0 - Double(index) * 0.05)
                    .offset(y: isTop ? 0 : CGFloat(index) * 8)
                    .zIndex(Double(3 - index))
                    .gesture(isTop ? dragGesture : nil)
                    .simultaneousGesture(isTop ? longPressGesture : nil)
                    .animation(.spring(response: 0.3), value: dragOffset)
            }

            // Direction indicators overlay
            DirectionIndicatorsOverlay(
                viewModel: viewModel,
                dragTranslation: dragOffset,
                isSharedMode: isSharedMode
            )
        }
    }

    // MARK: - Gestures

    private var longPressGesture: some Gesture {
        LongPressGesture(minimumDuration: 0.5)
            .onEnded { _ in
                withAnimation(.spring(response: 0.3)) {
                    isSharedMode.toggle()
                }
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
            }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
                cardRotation = Double(value.translation.width / 20)
            }
            .onEnded { value in
                let direction = SwipeDirection.from(translation: value.translation)
                let magnitude = sqrt(
                    pow(value.translation.width, 2) + pow(value.translation.height, 2)
                )

                if magnitude > swipeThreshold {
                    if isSharedMode {
                        commitSwipe(direction: direction, shared: true)
                    } else if viewModel.directionMap[direction] != nil {
                        commitSwipe(direction: direction, shared: false)
                    } else if viewModel.needsPicker {
                        showPersonPicker = true
                        resetCard()
                    } else {
                        resetCard()
                    }
                } else {
                    resetCard()
                }
            }
    }

    private func commitSwipe(direction: SwipeDirection, shared: Bool) {
        let offscreenOffset = offscreenPosition(for: direction)
        withAnimation(.easeOut(duration: 0.3)) {
            dragOffset = offscreenOffset
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            viewModel.assignCurrent(direction: direction, isSharedMode: shared)
            dragOffset = .zero
            cardRotation = 0
            isSharedMode = false
        }
    }

    private func resetCard() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            dragOffset = .zero
            cardRotation = 0
        }
    }

    private func offscreenPosition(for direction: SwipeDirection) -> CGSize {
        switch direction {
        case .left: return CGSize(width: -500, height: 0)
        case .right: return CGSize(width: 500, height: 0)
        case .up: return CGSize(width: 0, height: -600)
        case .down: return CGSize(width: 0, height: 600)
        }
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        HStack(spacing: 24) {
            Button {
                viewModel.undo()
            } label: {
                Label("Undo", systemImage: "arrow.uturn.backward")
                    .font(.subheadline)
            }
            .disabled(viewModel.undoStack.isEmpty)

            Button {
                withAnimation(.spring(response: 0.3)) {
                    isSharedMode.toggle()
                }
            } label: {
                Label("Shared", systemImage: isSharedMode ? "person.2.fill" : "person.2")
                    .font(.subheadline)
            }
            .tint(isSharedMode ? .orange : .secondary)

            if viewModel.needsPicker {
                Button {
                    showPersonPicker = true
                } label: {
                    Label("Pick Person", systemImage: "hand.tap")
                        .font(.subheadline)
                }
            }
        }
        .padding()
        .padding(.bottom, 8)
    }

    // MARK: - Completion View

    private var completionView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            Text("All items assigned!")
                .font(.title2.bold())
            Text("Review the split summary")
                .foregroundStyle(.secondary)

            NavigationLink("View Summary") {
                SummaryScreen(session: session)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            Spacer()
        }
    }

    // MARK: - Person Picker Sheet

    private var personPickerSheet: some View {
        NavigationStack {
            List(session.people) { person in
                Button {
                    viewModel.assignCurrent(to: person)
                    showPersonPicker = false
                } label: {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color(hex: person.colorHex))
                            .frame(width: 28, height: 28)
                        Text(person.name)
                            .font(.body)
                        Spacer()
                    }
                }
            }
            .navigationTitle("Assign to...")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { showPersonPicker = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Helpers

    private func directionArrow(_ direction: SwipeDirection) -> String {
        switch direction {
        case .left: return "←"
        case .right: return "→"
        case .up: return "↑"
        case .down: return "↓"
        }
    }

    private func directionOrder(_ direction: SwipeDirection) -> Int {
        switch direction {
        case .left: return 0
        case .right: return 1
        case .up: return 2
        case .down: return 3
        }
    }
}
