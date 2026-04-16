//
//  LiveRowsExample.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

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
                    FeedCell(row: row, ticker: ticker)
                }
            }
            .padding(20)
        }
        .navigationTitle("Live feed")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
        .task { await ticker.run() }
    }
}
