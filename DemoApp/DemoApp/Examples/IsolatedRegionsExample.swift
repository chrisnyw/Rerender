import SwiftUI
import Rerender

struct IsolatedRegionsExample: View {
    @Environment(RerenderStore.self) private var rerenderStore
    @State private var ticker = Ticker()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Top region reads `ticker.tick` and re-renders twice a second. Bottom region never reads the ticker and stays pinned at 1× forever.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                liveRegion
                staticRegion
            }
            .padding(20)
        }
        .navigationTitle("Isolated regions")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
        .task { await ticker.run() }
    }

    private var liveRegion: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Live", systemImage: "dot.radiowaves.left.and.right")
                .font(.caption.bold())
                .foregroundStyle(.green)

            LiveTickCard(ticker: ticker)
                .rerender("Isolated/LiveCard")

            LivePulse(ticker: ticker)
                .rerender("Isolated/LivePulse")
        }
        .padding(16)
        .background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private var staticRegion: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Static", systemImage: "square.stack.3d.up")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            StaticAccountCard(name: "Chris Ng", email: "chris@example.com", handle: "@cng")
                .rerender("Isolated/Account/Chris")

            StaticAccountCard(name: "Sarah Lee", email: "sarah@example.com", handle: "@sarahlee")
                .rerender("Isolated/Account/Sarah")

            StaticAccountCard(name: "Noah Park", email: "noah@example.com", handle: "@np")
                .rerender("Isolated/Account/Noah")
        }
        .padding(16)
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct LiveTickCard: View {
    let ticker: Ticker

    var body: some View {
        HStack {
            Text("Active timer")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text("\(ticker.tick)")
                .font(.title2.monospacedDigit().bold())
                .foregroundStyle(.green)
        }
        .padding(14)
        .background(.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct LivePulse: View {
    let ticker: Ticker

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(ticker.tick % 5 == index ? Color.green : Color.green.opacity(0.2))
                    .frame(width: 10, height: 10)
            }
            Spacer()
            Text("pulse")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct StaticAccountCard: View {
    let name: String
    let email: String
    let handle: String

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(.secondary.opacity(0.3))
                .frame(width: 36, height: 36)
                .overlay {
                    Text(initials)
                        .font(.caption.bold())
                }
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.subheadline.bold())
                Text(email).font(.caption).foregroundStyle(.secondary)
                Text(handle).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 10))
    }

    private var initials: String {
        name.split(separator: " ").compactMap(\.first).map(String.init).joined()
    }
}
