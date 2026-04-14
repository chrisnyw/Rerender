import SwiftUI

public extension View {
    func rerenderHUD(alignment: Alignment = .topTrailing) -> some View {
        modifier(RerenderHUDModifier(alignment: alignment))
    }
}

struct RerenderHUDModifier: ViewModifier {
    let alignment: Alignment

    func body(content: Content) -> some View {
        #if DEBUG
        content.overlay(alignment: alignment) {
            RerenderHUDPanel()
                .padding(8)
        }
        #else
        content
        #endif
    }
}

#if DEBUG
struct RerenderHUDPanel: View {
    @State private var isExpanded: Bool = true
    private let store = RerenderStore.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if isExpanded {
                Divider()
                list
                footer
            }
        }
        .padding(10)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(.white.opacity(0.15))
        )
        .frame(width: 280)
        .font(.system(.caption, design: .monospaced))
        .shadow(radius: 6)
    }

    private var header: some View {
        HStack {
            Image(systemName: "gauge.with.dots.needle.bottom.50percent")
            Text("Rerender")
                .font(.caption.bold())
            Spacer()
            Button {
                withAnimation(.snappy) { isExpanded.toggle() }
            } label: {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
            }
            .buttonStyle(.plain)
        }
    }

    private var list: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(sortedKeys, id: \.self) { key in
                    if let stats = store.stats[key] {
                        row(key: key, stats: stats)
                    }
                }
            }
        }
        .frame(maxHeight: 260)
    }

    private var footer: some View {
        HStack {
            Button("Reset") { store.reset() }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            Spacer()
            Text("\(store.stats.count) tracked")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private var sortedKeys: [ViewKey] {
        store.stats.keys.sorted { lhs, rhs in
            (store.stats[lhs]?.count ?? 0) > (store.stats[rhs]?.count ?? 0)
        }
    }

    private func row(key: ViewKey, stats: RerenderStore.Stats) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(key.label)
                    .font(.caption2.bold())
                Text(stats.lastReason)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            Spacer(minLength: 4)
            Text("\(stats.count)×")
                .font(.caption2.monospacedDigit().bold())
                .foregroundStyle(color(for: stats.count))
        }
        .padding(.vertical, 2)
    }

    private func color(for count: Int) -> Color {
        switch count {
        case ..<5: return .green
        case ..<20: return .yellow
        default: return .red
        }
    }
}
#endif
