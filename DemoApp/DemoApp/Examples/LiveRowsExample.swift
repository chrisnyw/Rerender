import SwiftUI
import Rerender

struct LiveRowsExample: View {
    @Environment(RerenderStore.self) private var rerenderStore
    @State private var ticker = Ticker()

    private let rows: [FeedRow] = [
        FeedRow(id: "1", title: "Deployment pipeline", subtitle: "main @ 2fe8ac1",                isLive: true),
        FeedRow(id: "2", title: "Quarterly planning doc", subtitle: "Last edited 3 days ago",    isLive: false),
        FeedRow(id: "3", title: "Checkout service",      subtitle: "p99 latency",                 isLive: true),
        FeedRow(id: "4", title: "Onboarding tutorial",    subtitle: "Draft",                       isLive: false),
        FeedRow(id: "5", title: "Design review notes",    subtitle: "Approved",                    isLive: false),
        FeedRow(id: "6", title: "Live support queue",     subtitle: "Agents online",               isLive: true),
        FeedRow(id: "7", title: "2026 roadmap",           subtitle: "Q2 milestones",               isLive: false),
        FeedRow(id: "8", title: "Vendor contracts",       subtitle: "Annual renewal",              isLive: false),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                Text("A feed where only three rows subscribe to `ticker.tick` inside their own leaf views. The other five never re-render after first appearing.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 4)

                ForEach(rows) { row in
                    feedCell(for: row)
                }
            }
            .padding(20)
        }
        .navigationTitle("Live feed")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
        .task { await ticker.run() }
    }

    @ViewBuilder
    private func feedCell(for row: FeedRow) -> some View {
        if row.isLive {
            LiveFeedRow(item: row, ticker: ticker)
                .rerender("Feed/Live/\(row.id)")
        } else {
            StaticFeedRow(item: row)
                .rerender("Feed/Static/\(row.id)")
        }
    }
}

struct FeedRow: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let isLive: Bool
}

private struct LiveFeedRow: View {
    let item: FeedRow
    let ticker: Ticker

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(.green)
                .frame(width: 10, height: 10)
                .opacity(ticker.tick.isMultiple(of: 2) ? 1 : 0.25)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.subheadline.bold())
                Text("\(item.subtitle) · tick \(ticker.tick)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("LIVE")
                .font(.caption2.bold())
                .foregroundStyle(.green)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.green.opacity(0.15), in: Capsule())
        }
        .padding(12)
        .background(.green.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct StaticFeedRow: View {
    let item: FeedRow

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "doc.text")
                .foregroundStyle(.secondary)
                .frame(width: 10)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title).font(.subheadline.bold())
                Text(item.subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .background(.secondary.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
    }
}
