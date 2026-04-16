//
//  FeedCell.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct FeedRow: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let isLive: Bool
}

struct FeedCell: View {
    let row: FeedRow
    let ticker: Ticker

    var body: some View {
        if row.isLive {
            LiveFeedRow(item: row, ticker: ticker)
                .rerender("Feed/Live/\(row.id)")
        } else {
            StaticFeedRow(item: row)
                .rerender("Feed/Static/\(row.id)")
        }
    }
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
