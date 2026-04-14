import Foundation
import Observation

@MainActor
@Observable
public final class RerenderStore {
    public static let shared = RerenderStore()

    public struct Stats: Sendable, Equatable {
        public var count: Int = 0
        public var lastDurationNanos: UInt64 = 0
        public var totalDurationNanos: UInt64 = 0
        public var lastReason: String = ""
        public var lastUpdate: Date = .distantPast

        public var averageDurationNanos: UInt64 {
            count == 0 ? 0 : totalDurationNanos / UInt64(count)
        }
    }

    public private(set) var stats: [ViewKey: Stats] = [:]
    public var isEnabled: Bool = true

    @ObservationIgnored
    private var snapshots: [ViewKey: [String: String]] = [:]

    private init() {}

    func record(
        key: ViewKey,
        durationNanos: UInt64,
        snapshot: [String: String]
    ) {
        guard isEnabled else { return }

        let previousSnapshot = snapshots[key]
        let existing = stats[key]

        let reason: String
        if existing == nil {
            reason = "initial"
        } else if let prev = previousSnapshot {
            let changed = MirrorDiff.changedKeys(previous: prev, current: snapshot)
            reason = changed.isEmpty ? "<external signal>" : changed.joined(separator: ", ")
        } else {
            reason = "<external signal>"
        }

        snapshots[key] = snapshot

        var entry = existing ?? Stats()
        entry.count += 1
        entry.lastDurationNanos = durationNanos
        entry.totalDurationNanos &+= durationNanos
        entry.lastReason = reason
        entry.lastUpdate = Date()
        stats[key] = entry
    }

    public func reset() {
        stats.removeAll()
        snapshots.removeAll()
    }
}
