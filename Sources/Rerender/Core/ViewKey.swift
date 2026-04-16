//
//  ViewKey.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

/// Stable identifier for a `.rerender()` call site.
///
/// Two views are considered the same row in the HUD if they share the
/// same ``label``, ``file``, and ``line``.
public struct ViewKey: Hashable, Sendable, Codable {
    /// The label used in the HUD — either the explicit string passed
    /// to `.rerender("…")` or the file's basename when no label was given.
    public let label: String

    /// `#fileID` of the call site.
    public let file: String

    /// `#line` of the call site.
    public let line: Int

    /// Creates a view key. If `label` is `nil`, the file's basename is used.
    public init(label: String?, file: String, line: Int) {
        self.label = label ?? Self.lastPathComponent(file)
        self.file = file
        self.line = line
    }

    /// A human-readable identifier suitable for display:
    /// `"<label> · <fileBasename>:<line>"`.
    public var displayName: String {
        "\(label) · \(Self.lastPathComponent(file)):\(line)"
    }

    private static func lastPathComponent(_ path: String) -> String {
        path.split(separator: "/").last.map(String.init) ?? path
    }
}
