#if DEBUG
import SwiftUI

struct HUDFooter: View {
    let count: Int
    let onReset: () -> Void

    var body: some View {
        HStack {
            Button("Reset", action: onReset)
                .buttonStyle(.bordered)
                .controlSize(.mini)
            Spacer()
            Text("\(count) tracked")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
#endif
