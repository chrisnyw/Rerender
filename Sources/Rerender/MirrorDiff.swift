import Foundation

enum MirrorDiff {
    static func snapshot(_ value: Any) -> [String: String] {
        let mirror = Mirror(reflecting: value)
        var result: [String: String] = [:]
        for child in mirror.children {
            guard let label = child.label else { continue }
            result[label] = String(describing: child.value)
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
