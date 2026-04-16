//
//  RerenderFrameKey.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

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
