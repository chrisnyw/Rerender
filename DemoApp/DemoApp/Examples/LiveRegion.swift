//
//  LiveRegion.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct LiveRegion: View {
    let ticker: Ticker

    var body: some View {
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
        let currentTick = ticker.tick
        HStack(spacing: 6) {
            ForEach(0..<5, id: \.self) { index in
                Circle()
                    .fill(currentTick % 5 == index ? Color.green : Color.green.opacity(0.2))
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
