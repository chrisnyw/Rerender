import SwiftUI

struct LiveBadge: View {
    var body: some View {
        Label("Live", systemImage: "dot.radiowaves.left.and.right")
            .foregroundStyle(.green)
            .font(.caption)
    }
}
