//
//  MirrorDiff.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import Observation

enum MirrorDiff {
    static func snapshot(_ value: Any, depth: Int = 0) -> [String: String] {
        let mirror = Mirror(reflecting: value)
        var result: [String: String] = [:]
        for child in mirror.children {
            guard var label = child.label else { continue }
            if depth > 0, label.hasPrefix("_") {
                label = String(label.dropFirst())
            }
            if depth < 1, child.value is any Observable {
                let nested = snapshot(child.value, depth: depth + 1)
                for (nestedKey, nestedValue) in nested {
                    result["\(label).\(nestedKey)"] = nestedValue
                }
            } else {
                result[label] = String(describing: child.value)
            }
        }
        return result
    }

    static func changedKeys(
        previous: [String: String],
        current: [String: String]
    ) -> [String] {
        var changed: [String] = []
        let allKeys = Set(previous.keys).union(current.keys)
        for key in allKeys where previous[key] != current[key] {
            changed.append(key)
        }
        return changed.sorted()
    }
}
