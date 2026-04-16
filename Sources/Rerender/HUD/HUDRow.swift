//
//  HUDRow.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
import SwiftUI

struct HUDRow: View {
    let key: ViewKey
    let stats: RerenderStore.Stats
    let isExpanded: Bool
    let isConsoleLoggingEnabled: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button(action: handleTap) {
                HStack(alignment: .top, spacing: 8) {
                    if stats.hangCount > 0 {
                        Text("HANG")
                            .font(.system(size: 7, weight: .black))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 3)
                            .padding(.vertical, 1)
                            .background(.red, in: Capsule())
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        Text(key.label)
                            .font(.caption2.bold())
                        Text(stats.lastReason)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    Spacer(minLength: 4)
                    Text("\(stats.count)×")
                        .font(.caption2.monospacedDigit().bold())
                        .foregroundStyle(countColor)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(alignment: .leading, spacing: 2) {
                    Text("body \(formatNanos(stats.lastBodyDurationNanos)) last · \(formatNanos(stats.averageBodyDurationNanos)) avg")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text("total \(formatNanos(stats.lastDurationNanos)) last · \(formatNanos(stats.averageDurationNanos)) avg")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    if stats.hangCount > 0 {
                        Text("\(stats.hangCount) hang\(stats.hangCount == 1 ? "" : "s") · last \(formatNanos(stats.lastHangDurationNanos))")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.red)
                    }
                    Text(key.displayName)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .padding(.leading, 4)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.vertical, 2)
    }

    private func handleTap() {
        if isConsoleLoggingEnabled { printDetails() }
        onTap()
    }

    private func printDetails() {
        print("""
        [Rerender] \(key.label)
          Count:    \(stats.count)
          Reason:   \(stats.lastReason)
          Body:     \(formatNanos(stats.lastBodyDurationNanos)) last / \(formatNanos(stats.averageBodyDurationNanos)) avg
          Total:    \(formatNanos(stats.lastDurationNanos)) last / \(formatNanos(stats.averageDurationNanos)) avg / \(formatNanos(stats.totalDurationNanos)) total
          Hangs:    \(stats.hangCount)
          Updated:  \(stats.lastUpdate)
          Key:      \(key.displayName)
        """)
    }

    private var countColor: Color {
        switch stats.count {
        case ..<5:  .green
        case ..<20: .yellow
        default:    .red
        }
    }

    private func formatNanos(_ nanos: UInt64) -> String {
        let us = Double(nanos) / 1_000
        if us < 1_000 {
            return "\(Int(us))μs"
        }
        let ms = us / 1_000
        return String(format: "%.2fms", ms)
    }
}
#endif
