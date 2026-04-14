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
        NavigationStack {
            ScrollView {
                Group {
                    switch mode {
                    case .wasteful: WastefulExample()
                    case .optimized: OptimizedExample()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .navigationTitle("Rerender")
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .top, spacing: 0) {
                ModeBar(mode: $mode)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset", action: resetCounts)
                }
            }
        }
        .rerenderHUD()
        .onChange(of: mode) { resetCounts() }
    }

    private func resetCounts() {
        RerenderStore.shared.reset()
    }
}
