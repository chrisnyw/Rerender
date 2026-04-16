//
//  Rerender.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import os

#if DEBUG
private let rerenderSignposter = OSSignposter(subsystem: "com.rerender", category: "BodyEval")
#endif

/// A view wrapper that records each body re-evaluation of its content to
/// the injected ``RerenderStore``.
///
/// Prefer the ``SwiftUI/View/rerender(_:file:line:)`` modifier over
/// instantiating this type directly:
///
///     ChildView().rerender("CartTotal")
///
/// In `DEBUG` builds, the wrapper's `body` evaluates the wrapped content's
/// `body` once to subscribe to its observable reads, snapshots its stored
/// properties via `Mirror` (recursing into `@Observable` references for
/// keypath-level attribution), and dispatches a record to the store.
/// An `os_signpost` interval is emitted around the body evaluation under
/// the `com.rerender.BodyEval` subsystem for Instruments profiling.
/// In release builds it compiles to a transparent passthrough.
public struct Rerender<Content: View>: View {
    @Environment(RerenderStore.self) private var store: RerenderStore?

    private let label: String?
    private let file: String
    private let line: Int
    private let content: () -> Content

    /// Creates a render-counting wrapper around `content`.
    ///
    /// - Parameters:
    ///   - label: Stable name shown in the HUD. Pass an explicit string
    ///     for anything long-lived; otherwise the call site's
    ///     `#fileID:#line` is used as a fallback.
    ///   - file: Defaults to `#fileID`. Usually leave at the default.
    ///   - line: Defaults to `#line`. Usually leave at the default.
    ///   - content: The view to wrap and count.
    public init(
        _ label: String? = nil,
        file: String = #fileID,
        line: Int = #line,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.label = label
        self.file = file
        self.line = line
        self.content = content
    }

    public var body: some View {
        #if DEBUG
        guard let store, store.isEnabled else {
            return content()
        }

        let clock = ContinuousClock()
        let start = clock.now
        let view = content()

        let key = ViewKey(label: label, file: file, line: line)
        let signpostID = rerenderSignposter.makeSignpostID()
        let signpostState = rerenderSignposter.beginInterval("body", id: signpostID, "\(key.label)")
        _ = view.body
        rerenderSignposter.endInterval("body", signpostState)
        let bodyEnd = clock.now

        let snapshot = MirrorDiff.snapshot(view)
        let totalEnd = clock.now

        let bodyNanos = Self.nanoseconds(from: bodyEnd - start)
        let totalNanos = Self.nanoseconds(from: totalEnd - start)

        Task { @MainActor in
            store.record(
                key: key,
                durationNanos: totalNanos,
                bodyDurationNanos: bodyNanos,
                snapshot: snapshot
            )
        }
        return view
        #else
        return content()
        #endif
    }

    #if DEBUG
    private static func nanoseconds(from duration: Duration) -> UInt64 {
        let comps = duration.components
        let seconds = UInt64(max(0, comps.seconds))
        let nsFromAttos = UInt64(max(0, comps.attoseconds / 1_000_000_000))
        return seconds &* 1_000_000_000 &+ nsFromAttos
    }
    #endif
}

public extension View {
    /// Wraps `self` in a render-counting modifier. Every body
    /// re-evaluation is recorded against the injected ``RerenderStore``
    /// and shown in the HUD attached via ``rerenderHUD(alignment:)``.
    ///
    ///     MyView()
    ///         .rerender("CartTotal")
    ///
    /// In release builds this call expands to a no-op.
    ///
    /// - Parameters:
    ///   - label: Stable name shown in the HUD. Defaults to the call
    ///     site's `#fileID:#line` for inferred identity — pass an
    ///     explicit string for views that may be moved or renamed.
    ///   - file: Defaults to `#fileID`. Usually leave at the default.
    ///   - line: Defaults to `#line`. Usually leave at the default.
    func rerender(
        _ label: String? = nil,
        file: String = #fileID,
        line: Int = #line
    ) -> some View {
        #if DEBUG
        Rerender(label, file: file, line: line) { self }
            .anchorPreference(key: RerenderFrameKey.self, value: .bounds) { anchor in
                [ViewKey(label: label, file: file, line: line): anchor]
            }
        #else
        Rerender(label, file: file, line: line) { self }
        #endif
    }
}
