import SwiftUI
import Rerender

struct WastefulExample: View {
    @State private var ticker = Ticker()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("A dashboard whose parent body reads `ticker.tick` directly. Every tick invalidates every child — even the ones whose inputs never change.")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                HStack(spacing: 16) {
                    DashboardHeader(title: "Revenue")
                        .rerender("Wasteful/Header")
                    LiveClock(tick: ticker.tick)
                        .rerender("Wasteful/LiveClock")
                    LiveBadge()
                        .rerender("Wasteful/LiveBadge")
                }

                ChartCard(label: "Revenue", value: "$12,930", delta: "+4.2%")
                    .rerender("Wasteful/ChartCard/Revenue")
                ChartCard(label: "Active users", value: "1,204", delta: "+12")
                    .rerender("Wasteful/ChartCard/Users")
                ChartCard(label: "Error rate", value: "0.34%", delta: "−0.1%")
                    .rerender("Wasteful/ChartCard/Errors")

                Text("Tick: \(ticker.tick)")
                    .font(.system(.title, design: .monospaced).bold())
                    .foregroundStyle(.tint)
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .navigationTitle("Wasteful dashboard")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { RerenderStore.shared.reset() }
    }
}

private struct DashboardHeader: View {
    let title: String
    var body: some View {
        Text(title).font(.headline)
    }
}

private struct LiveClock: View {
    let tick: Int
    var body: some View {
        Label("Tick \(tick)", systemImage: "clock")
            .monospacedDigit()
            .font(.caption)
    }
}

private struct LiveBadge: View {
    var body: some View {
        Label("Live", systemImage: "dot.radiowaves.left.and.right")
            .foregroundStyle(.green)
            .font(.caption)
    }
}

private struct ChartCard: View {
    let label: String
    let value: String
    let delta: String
    var body: some View {
        HStack {
            Text(label).font(.headline)
            Spacer()
            Text(value).font(.title3.monospacedDigit())
            Text(delta)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
    }
}
