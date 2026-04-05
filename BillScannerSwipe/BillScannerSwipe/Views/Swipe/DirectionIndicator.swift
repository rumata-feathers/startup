import SwiftUI

struct DirectionIndicator: View {
    let personName: String
    let color: Color
    let direction: SwipeDirection
    let opacity: Double

    var body: some View {
        Text(personName)
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(color)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(color.opacity(0.15), in: Capsule())
            .opacity(opacity)
    }

    /// Returns the alignment for positioning this indicator.
    var alignment: Alignment {
        switch direction {
        case .left: return .leading
        case .right: return .trailing
        case .up: return .top
        case .down: return .bottom
        }
    }
}

/// Overlay showing all direction indicators during drag.
struct DirectionIndicatorsOverlay: View {
    let viewModel: SwipeViewModel
    let dragTranslation: CGSize
    let isSharedMode: Bool

    private var dragMagnitude: Double {
        sqrt(pow(dragTranslation.width, 2) + pow(dragTranslation.height, 2))
    }

    var body: some View {
        ZStack {
            if isSharedMode {
                VStack {
                    Label("SHARED", systemImage: "person.2.fill")
                        .font(.title3.bold())
                        .foregroundStyle(.orange)
                        .padding()
                        .background(.orange.opacity(0.15), in: Capsule())
                        .opacity(min(1, dragMagnitude / 60))
                    Spacer()
                }
                .padding(.top, 20)
            } else {
                // Left indicator
                if let name = viewModel.personName(for: .left) {
                    HStack {
                        DirectionIndicator(
                            personName: name,
                            color: viewModel.personColor(for: .left),
                            direction: .left,
                            opacity: dragTranslation.width < -20 ? min(1, abs(dragTranslation.width) / 120) : 0
                        )
                        Spacer()
                    }
                    .padding(.leading, 20)
                }

                // Right indicator
                if let name = viewModel.personName(for: .right) {
                    HStack {
                        Spacer()
                        DirectionIndicator(
                            personName: name,
                            color: viewModel.personColor(for: .right),
                            direction: .right,
                            opacity: dragTranslation.width > 20 ? min(1, dragTranslation.width / 120) : 0
                        )
                    }
                    .padding(.trailing, 20)
                }

                // Up indicator
                if let name = viewModel.personName(for: .up) {
                    VStack {
                        DirectionIndicator(
                            personName: name,
                            color: viewModel.personColor(for: .up),
                            direction: .up,
                            opacity: dragTranslation.height < -20 ? min(1, abs(dragTranslation.height) / 120) : 0
                        )
                        Spacer()
                    }
                    .padding(.top, 20)
                }

                // Down indicator
                if let name = viewModel.personName(for: .down) {
                    VStack {
                        Spacer()
                        DirectionIndicator(
                            personName: name,
                            color: viewModel.personColor(for: .down),
                            direction: .down,
                            opacity: dragTranslation.height > 20 ? min(1, dragTranslation.height / 120) : 0
                        )
                    }
                    .padding(.bottom, 20)
                }
            }
        }
    }
}
