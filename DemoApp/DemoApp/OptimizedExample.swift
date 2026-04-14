import SwiftUI
import Rerender

struct OptimizedExample: View {
    @State private var ticker = Ticker()

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Same dashboard. The tick-reading views are now isolated leaves — the parent body no longer reads `ticker.tick`, so SwiftUI stops invalidating the static siblings.")
                .font(.callout)
                .foregroundStyle(.secondary)

            HStack(spacing: 16) {
                DashboardHeader(title: "Revenue")
                    .rerender("Header")
                LiveClock(ticker: ticker)
                    .rerender("LiveClock")
                LiveBadge()
                    .rerender("LiveBadge")
            }

            ChartCard(label: "Revenue", value: "$12,930", delta: "+4.2%")
                .rerender("ChartCard/Revenue")
            ChartCard(label: "Active users", value: "1,204", delta: "+12")
                .rerender("ChartCard/Users")
            ChartCard(label: "Error rate", value: "0.34%", delta: "−0.1%")
                .rerender("ChartCard/Errors")

            BigTick(ticker: ticker)
                .padding(.top, 8)
        }
        .padding(20)
    }
}

private struct DashboardHeader: View {
    let title: String
    var body: some View {
        Text(title).font(.headline)
    }
}

private struct LiveClock: View {
    let ticker: Ticker
    var body: some View {
        Label("Tick \(ticker.tick)", systemImage: "clock")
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

private struct BigTick: View {
    let ticker: Ticker
    var body: some View {
        Text("Tick: \(ticker.tick)")
            .font(.system(.title, design: .monospaced).bold())
            .foregroundStyle(.tint)
    }
}
