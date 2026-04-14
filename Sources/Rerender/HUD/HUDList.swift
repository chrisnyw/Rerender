#if DEBUG
import SwiftUI

struct HUDList: View {
    let store: RerenderStore

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(sortedKeys, id: \.self) { key in
                    if let stats = store.stats[key] {
                        HUDRow(key: key, stats: stats)
                    }
                }
            }
        }
        .frame(maxHeight: 260)
    }

    private var sortedKeys: [ViewKey] {
        store.stats.keys.sorted { lhs, rhs in
            (store.stats[lhs]?.count ?? 0) > (store.stats[rhs]?.count ?? 0)
        }
    }
}
#endif
