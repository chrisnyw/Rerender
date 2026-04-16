//
//  RerenderStore.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import Foundation
import Observation

/// The main-actor store that aggregates render statistics for every
/// ``rerender(_:file:line:)``-wrapped view in the app.
///
/// Create one instance in your app's root and inject it via the SwiftUI
/// environment. ``Rerender`` and the HUD modifier both read the store
/// from the environment:
///
///     @main
///     struct MyApp: App {
///         @State private var rerenderStore = RerenderStore()
///
///         var body: some Scene {
///             WindowGroup {
///                 ContentView()
///                     .environment(rerenderStore)
///             }
///         }
///     }
///
/// Views that want to read stats or call ``reset()`` can access the
/// same instance via `@Environment(RerenderStore.self)`. To pause all
/// tracking without removing call sites, set ``isEnabled`` to `false`.
@MainActor
@Observable
public final class RerenderStore {
    /// Per-view render statistics shown in the HUD.
    public struct Stats: Sendable, Equatable, Codable {
        /// Total body re-evaluations recorded for this view since the
        /// last reset.
        public var count: Int = 0

        /// Wall-clock duration of the most recent record, in nanoseconds.
        /// Includes one inner body evaluation plus reflection overhead.
        public var lastDurationNanos: UInt64 = 0

        /// Sum of all recorded durations since the last reset.
        public var totalDurationNanos: UInt64 = 0

        /// Duration of the inner view's body evaluation only (excludes
        /// wrapper overhead and reflection), in nanoseconds. Corresponds
        /// to the `os_signpost` interval emitted under the
        /// `com.rerender.BodyEval` subsystem.
        public var lastBodyDurationNanos: UInt64 = 0

        /// Sum of all body-eval durations since the last reset.
        public var totalBodyDurationNanos: UInt64 = 0

        /// Reason for the most recent re-render. One of:
        /// - `"initial"` — first record for this view.
        /// - A comma-joined list of changed stored-property names —
        ///   e.g. `"ticker.tick"` (including keypaths into `@Observable`
        ///   models).
        /// - `"<external signal>"` — the view's struct and its
        ///   observable models didn't change but the body ran anyway.
        public var lastReason: String = ""

        /// Wall-clock timestamp of the most recent record.
        public var lastUpdate: Date = .distantPast

        /// Number of main-thread hangs (>250ms) detected while this
        /// view was the most recently rendered `.rerender()` call site.
        public var hangCount: Int = 0

        /// Duration of the most recent hang attributed to this view,
        /// in nanoseconds.
        public var lastHangDurationNanos: UInt64 = 0

        /// Mean total duration across all records, in nanoseconds.
        public var averageDurationNanos: UInt64 {
            count == 0 ? 0 : totalDurationNanos / UInt64(count)
        }

        /// Mean body-eval duration across all records, in nanoseconds.
        public var averageBodyDurationNanos: UInt64 {
            count == 0 ? 0 : totalBodyDurationNanos / UInt64(count)
        }
    }

    /// All recorded statistics keyed by view call site.
    public private(set) var stats: [ViewKey: Stats] = [:]

    /// When `false`, the `.rerender()` modifier short-circuits all
    /// snapshot and recording work. Defaults to `true`.
    public var isEnabled: Bool = true

    /// When `false`, tapping a HUD row no longer prints stats to the
    /// Xcode console. Defaults to `true`.
    public var isConsoleLoggingEnabled: Bool = true

    /// The currently highlighted view key, set by tapping a HUD row.
    /// The HUD modifier uses this to draw a pulse-border overlay at
    /// the tapped view's on-screen position.
    public var highlightedKey: ViewKey?

    /// Main-thread responsiveness threshold in milliseconds. Hangs
    /// exceeding this value are attributed to the most recently
    /// rendered view. Defaults to `250`.
    @ObservationIgnored
    public var hangThresholdMilliseconds: Int = 250

    @ObservationIgnored
    private var snapshots: [ViewKey: [String: String]] = [:]

    @ObservationIgnored
    private var lastRecordedKey: ViewKey?

    @ObservationIgnored
    private var watchdogTask: Task<Void, Never>?

    /// Creates a new render store. Inject it into the SwiftUI
    /// environment so `.rerender()`-wrapped views and `.rerenderHUD()`
    /// can find it.
    public init() {
        #if DEBUG
        startHangWatchdog()
        #endif
    }

    deinit {
        watchdogTask?.cancel()
    }

    func record(
        key: ViewKey,
        durationNanos: UInt64,
        bodyDurationNanos: UInt64,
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
        lastRecordedKey = key

        var entry = existing ?? Stats()
        entry.count += 1
        entry.lastDurationNanos = durationNanos
        entry.totalDurationNanos &+= durationNanos
        entry.lastBodyDurationNanos = bodyDurationNanos
        entry.totalBodyDurationNanos &+= bodyDurationNanos
        entry.lastReason = reason
        entry.lastUpdate = .now
        stats[key] = entry
    }

    /// Highlights a view key for 1 second, drawing a pulse-border at
    /// its on-screen position via the HUD modifier.
    public func highlight(_ key: ViewKey) {
        highlightedKey = key
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(1))
            if self?.highlightedKey == key {
                self?.highlightedKey = nil
            }
        }
    }

    func recordHang(durationNanos: UInt64) {
        guard isEnabled else { return }
        guard let key = lastRecordedKey, var entry = stats[key] else { return }
        entry.hangCount += 1
        entry.lastHangDurationNanos = durationNanos
        stats[key] = entry
    }

    /// Clears all recorded statistics and snapshots. Existing call sites
    /// continue tracking from zero on the next render.
    public func reset() {
        stats.removeAll()
        snapshots.removeAll()
        lastRecordedKey = nil
        highlightedKey = nil
    }

    /// Container for JSON export, versioned so consumers can detect
    /// schema changes.
    public struct StatsExport: Codable, Sendable {
        public let version: Int
        public let exportDate: Date
        public let entries: [Entry]

        public struct Entry: Codable, Sendable {
            public let key: ViewKey
            public let stats: Stats
        }
    }

    /// Encodes all current stats as pretty-printed JSON.
    public func exportJSON() throws -> Data {
        let entries = stats
            .map { StatsExport.Entry(key: $0.key, stats: $0.value) }
            .sorted { $0.stats.count > $1.stats.count }
        let export = StatsExport(version: 1, exportDate: .now, entries: entries)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(export)
    }

    /// Convenience wrapper returning a UTF-8 JSON string.
    public func exportJSONString() throws -> String {
        String(data: try exportJSON(), encoding: .utf8) ?? "{}"
    }

    #if DEBUG
    /// Task.detached is correct here — the watchdog MUST run off the
    /// main actor to detect main-actor hangs. A regular Task inherits
    /// @MainActor isolation and would hang alongside it.
    private func startHangWatchdog() {
        watchdogTask = Task.detached(priority: .high) { [weak self] in
            while !Task.isCancelled {
                let clock = ContinuousClock()
                let start = clock.now
                await MainActor.run { }
                let elapsed = clock.now - start
                let threshold = await self?.hangThresholdMilliseconds ?? 250
                if elapsed > .milliseconds(threshold) {
                    let comps = elapsed.components
                    let nanos = UInt64(max(0, comps.seconds)) &* 1_000_000_000
                        &+ UInt64(max(0, comps.attoseconds / 1_000_000_000))
                    await self?.recordHang(durationNanos: nanos)
                }
                try? await Task.sleep(for: .milliseconds(100))
            }
        }
    }
    #endif
}
