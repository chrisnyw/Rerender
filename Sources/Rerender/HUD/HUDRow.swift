#if DEBUG
import SwiftUI

struct HUDRow: View {
    let key: ViewKey
    let stats: RerenderStore.Stats

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(key.label)
                    .font(.caption2.bold())
                Text(stats.lastReason)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer(minLength: 4)
            Text("\(stats.count)×")
                .font(.caption2.monospacedDigit().bold())
                .foregroundStyle(countColor)
        }
        .padding(.vertical, 2)
    }

    private var countColor: Color {
        switch stats.count {
        case ..<5:  .green
        case ..<20: .yellow
        default:    .red
        }
    }
}
#endif
