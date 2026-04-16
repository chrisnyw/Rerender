//
//  HUDCorner.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
import SwiftUI

enum HUDCorner: CaseIterable {
    case topLeading, topTrailing, bottomLeading, bottomTrailing

    init(alignment: Alignment) {
        switch alignment {
        case .topLeading:     self = .topLeading
        case .bottomLeading:  self = .bottomLeading
        case .bottomTrailing: self = .bottomTrailing
        default:              self = .topTrailing
        }
    }

    var alignment: Alignment {
        switch self {
        case .topLeading:     .topLeading
        case .topTrailing:    .topTrailing
        case .bottomLeading:  .bottomLeading
        case .bottomTrailing: .bottomTrailing
        }
    }

    static func nearest(to point: CGPoint, in size: CGSize) -> HUDCorner {
        let isLeft = point.x < size.width / 2
        let isTop  = point.y < size.height / 2
        switch (isTop, isLeft) {
        case (true, true):   return .topLeading
        case (true, false):  return .topTrailing
        case (false, true):  return .bottomLeading
        case (false, false): return .bottomTrailing
        }
    }
}
#endif
