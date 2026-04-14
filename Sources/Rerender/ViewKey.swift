public struct ViewKey: Hashable, Sendable {
    public let label: String
    public let file: String
    public let line: Int

    public init(label: String?, file: String, line: Int) {
        self.label = label ?? Self.lastPathComponent(file)
        self.file = file
        self.line = line
    }

    public var displayName: String {
        "\(label) · \(Self.lastPathComponent(file)):\(line)"
    }

    private static func lastPathComponent(_ path: String) -> String {
        path.split(separator: "/").last.map(String.init) ?? path
    }
}
