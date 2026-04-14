import SwiftUI

public struct Rerender<Content: View>: View {
    private let label: String?
    private let file: String
    private let line: Int
    private let content: () -> Content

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
        guard RerenderStore.shared.isEnabled else {
            return content()
        }

        let clock = ContinuousClock()
        let start = clock.now
        let view = content()
        _ = view.body
        let snapshot = MirrorDiff.snapshot(view)
        let elapsed = clock.now - start
        let nanos = Self.nanoseconds(from: elapsed)
        let key = ViewKey(label: label, file: file, line: line)

        Task { @MainActor in
            RerenderStore.shared.record(
                key: key,
                durationNanos: nanos,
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
    func rerender(
        _ label: String? = nil,
        file: String = #fileID,
        line: Int = #line
    ) -> some View {
        Rerender(label, file: file, line: line) { self }
    }
}
