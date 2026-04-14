import Foundation

public struct ViewKey: Hashable, Sendable {
    public let label: String
    public let file: String
    public let line: Int

    public init(label: String?, file: String, line: Int) {
        let fallback = (file as NSString).lastPathComponent
        self.label = label ?? fallback
        self.file = file
        self.line = line
    }

    public var displayName: String {
        let fileName = (file as NSString).lastPathComponent
        return "\(label) · \(fileName):\(line)"
    }
}
