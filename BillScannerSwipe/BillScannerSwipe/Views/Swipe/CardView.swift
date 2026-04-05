import SwiftUI

struct CardView: View {
    let item: LineItem
    let isTop: Bool
    var isSharedMode: Bool = false

    var body: some View {
        VStack(spacing: 16) {
            if item.quantity > 1 {
                Text("×\(item.quantity)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.secondary.opacity(0.1), in: Capsule())
            }

            Text(item.name)
                .font(.title2)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
                .lineLimit(3)

            Text(Currency.format(item.price))
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .monospacedDigit()

            if isSharedMode {
                Label("SHARED", systemImage: "person.2.fill")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.orange, in: Capsule())
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: 320)
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.background)
                .shadow(color: .black.opacity(isTop ? 0.15 : 0.05), radius: isTop ? 12 : 4, y: isTop ? 4 : 2)
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(isSharedMode ? Color.orange : Color.clear, lineWidth: 3)
        }
    }
}

#Preview {
    CardView(
        item: LineItem(name: "Organic Whole Milk", price: 5.49, quantity: 2),
        isTop: true
    )
    .padding()
}
