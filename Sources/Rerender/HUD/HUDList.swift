//
//  HUDList.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
import SwiftUI

struct HUDList: View {
    let store: RerenderStore
    @State private var expandedKey: ViewKey?

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(sortedKeys, id: \.self) { key in
                    if let stats = store.stats[key] {
                        HUDRow(
                            key: key,
                            stats: stats,
                            isExpanded: expandedKey == key,
                            isConsoleLoggingEnabled: store.isConsoleLoggingEnabled
                        ) {
                            withAnimation(.snappy) {
                                expandedKey = expandedKey == key ? nil : key
                            }
                            store.highlight(key)
                        }
                    }
                }
            }
        }
        .frame(maxHeight: 260)
    }

    private var sortedKeys: [ViewKey] {
        store.stats.keys.sorted { lhs, rhs in
            let lhsCount = store.stats[lhs]?.count ?? 0
            let rhsCount = store.stats[rhs]?.count ?? 0
            if lhsCount != rhsCount {
                return lhsCount > rhsCount
            }
            return lhs.label < rhs.label
        }
    }
}
#endif
