import Foundation
import Observation

/// The main-actor singleton that aggregates render statistics for every
/// ``rerender(_:file:line:)``-wrapped view in the app.
///
/// The store is read by the HUD and can also be inspected directly from
/// debug code. To pause all tracking without removing call sites, set
/// ``isEnabled`` to `false`.
@MainActor
@Observable
public final class RerenderStore {
    /// The shared store used by the `.rerender()` and `.rerenderHUD()`
    /// modifiers.
    public static let shared = RerenderStore()

    /// Per-view render statistics shown in the HUD.
    public struct Stats: Sendable, Equatable {
        /// Total body re-evaluations recorded for this view since the
        /// last reset.
        public var count: Int = 0

        /// Wall-clock duration of the most recent record, in nanoseconds.
        /// Includes one inner body evaluation plus reflection overhead,
        /// not just SwiftUI's body call.
        public var lastDurationNanos: UInt64 = 0

        /// Sum of all recorded durations since the last reset.
        public var totalDurationNanos: UInt64 = 0

        /// Reason for the most recent re-render. One of:
        /// - `"initial"` — first record for this view.
        /// - A comma-joined list of changed stored-property names —
        ///   e.g. `"tick, selection"`.
        /// - `"<external signal>"` — the view's struct didn't change but
        ///   its body ran anyway, usually because an `@Observable` model
        ///   mutated.
        public var lastReason: String = ""

        /// Wall-clock timestamp of the most recent record.
        public var lastUpdate: Date = .distantPast

        /// Mean duration across all records, in nanoseconds.
        public var averageDurationNanos: UInt64 {
            count == 0 ? 0 : totalDurationNanos / UInt64(count)
        }
    }

    /// All recorded statistics keyed by view call site.
    public private(set) var stats: [ViewKey: Stats] = [:]

    /// When `false`, the `.rerender()` modifier short-circuits all
    /// snapshot and recording work. Defaults to `true`.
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
        entry.lastUpdate = .now
        stats[key] = entry
    }

    /// Clears all recorded statistics and snapshots. Existing call sites
    /// continue tracking from zero on the next render.
    public func reset() {
        stats.removeAll()
        snapshots.removeAll()
    }
}
