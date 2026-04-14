import SwiftUI

struct ModeBar: View {
    @Binding var mode: ContentView.Mode

    var body: some View {
        VStack(spacing: 6) {
            Picker("Mode", selection: $mode) {
                ForEach(ContentView.Mode.allCases) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            Text("Flip the switch. Watch the counts diverge.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
    }
}
