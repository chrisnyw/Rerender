#if DEBUG
import SwiftUI

struct RerenderFrameKey: PreferenceKey {
    static let defaultValue: [ViewKey: Anchor<CGRect>] = [:]

    static func reduce(
        value: inout [ViewKey: Anchor<CGRect>],
        nextValue: () -> [ViewKey: Anchor<CGRect>]
    ) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}
#endif
