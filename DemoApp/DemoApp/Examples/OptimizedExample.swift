//
//  OptimizedExample.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct OptimizedExample: View {
    @Environment(RerenderStore.self) private var rerenderStore
    @State private var ticker = Ticker()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Same dashboard. The tick-reading views are now isolated leaves — the parent body no longer reads `ticker.tick`, so SwiftUI stops invalidating the static siblings.")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                HStack(spacing: 16) {
                    DashboardHeader(title: "Revenue")
                        .rerender("Optimized/Header")
                    LiveClock(ticker: ticker)
                        .rerender("Optimized/LiveClock")
                    LiveBadge()
                        .rerender("Optimized/LiveBadge")
                }

                ChartCard(label: "Revenue", value: "$12,930", delta: "+4.2%")
                    .rerender("Optimized/ChartCard/Revenue")
                ChartCard(label: "Active users", value: "1,204", delta: "+12")
                    .rerender("Optimized/ChartCard/Users")
                ChartCard(label: "Error rate", value: "0.34%", delta: "−0.1%")
                    .rerender("Optimized/ChartCard/Errors")

                BigTick(ticker: ticker)
                    .padding(.top, 8)
            }
            .padding(20)
        }
        .navigationTitle("Optimized dashboard")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
        .task { await ticker.run() }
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

private struct BigTick: View {
    let ticker: Ticker

    var body: some View {
        Text("Tick: \(ticker.tick)")
            .font(.system(.title, design: .monospaced).bold())
            .foregroundStyle(.tint)
    }
}
