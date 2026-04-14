import SwiftUI
import Rerender

struct ContentView: View {
    @State private var mode: Mode = .wasteful

    enum Mode: String, CaseIterable, Identifiable {
        case wasteful = "Wasteful"
        case optimized = "Optimized"
        var id: String { rawValue }
    }

    var body: some View {
        VStack(spacing: 0) {
            toolbar
            Divider()
            Group {
                switch mode {
                case .wasteful: WastefulExample()
                case .optimized: OptimizedExample()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .rerenderHUD()
        .onChange(of: mode) { _, _ in
            RerenderStore.shared.reset()
        }
    }

    private var toolbar: some View {
        HStack(spacing: 12) {
            Image(systemName: "gauge.with.dots.needle.bottom.50percent")
                .font(.title3)
            VStack(alignment: .leading, spacing: 1) {
                Text("Rerender demo")
                    .font(.headline)
                Text("Flip the switch. Watch the counts diverge.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Picker("Mode", selection: $mode) {
                ForEach(Mode.allCases) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 220)
            Button("Reset counts") {
                RerenderStore.shared.reset()
            }
        }
        .padding(14)
    }
}
