//
//  WastefulExample.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct WastefulExample: View {
    @Environment(RerenderStore.self) private var rerenderStore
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
        .onAppear { rerenderStore.reset() }
        .task { await ticker.run() }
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
