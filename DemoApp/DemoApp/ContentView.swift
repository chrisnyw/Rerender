import SwiftUI
import Rerender

struct ContentView: View {
    @Environment(RerenderStore.self) private var rerenderStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    exampleLink(
                        title: "Wasteful dashboard",
                        summary: "Parent body reads `ticker.tick`. Every sibling re-evaluates on every tick."
                    ) {
                        WastefulExample()
                    }
                    exampleLink(
                        title: "Optimized dashboard",
                        summary: "Same UI, but the tick read is pushed down to leaves. Only leaves invalidate."
                    ) {
                        OptimizedExample()
                    }
                } header: {
                    Text("Core lesson")
                } footer: {
                    Text("Identical UIs with wildly different rerender counts.")
                }

                Section {
                    exampleLink(
                        title: "Isolated regions",
                        summary: "A live top region and a static bottom region on the same screen."
                    ) {
                        IsolatedRegionsExample()
                    }
                    exampleLink(
                        title: "Live feed",
                        summary: "Eight-row feed where only three rows subscribe to the ticker."
                    ) {
                        LiveRowsExample()
                    }
                    exampleLink(
                        title: "User input — wasteful",
                        summary: "TextField, Slider, and Button at the parent — every keystroke re-renders everything below, including static cards."
                    ) {
                        UserInputExample()
                    }
                    exampleLink(
                        title: "User input — isolated",
                        summary: "Same controls, but wrapped in a leaf view that owns its own @State. Static cards stay at 1×."
                    ) {
                        UserInputIsolatedExample()
                    }
                } header: {
                    Text("Isolation patterns")
                } footer: {
                    Text("Different parts of the same screen re-render independently when dependencies are scoped correctly.")
                }
            }
            .navigationTitle("Rerender")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset", action: resetCounts)
                }
            }
        }
        .rerenderHUD()
    }

    @ViewBuilder
    private func exampleLink<Destination: View>(
        title: String,
        summary: String,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 4)
        }
    }

    private func resetCounts() {
        rerenderStore.reset()
    }
}
