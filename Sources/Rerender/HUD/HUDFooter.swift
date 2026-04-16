//
//  HUDFooter.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
import SwiftUI

struct HUDFooter: View {
    let count: Int
    let onReset: () -> Void
    let onCopy: () -> Void

    var body: some View {
        HStack {
            Button("Reset", action: onReset)
                .buttonStyle(.bordered)
                .controlSize(.mini)
            Button("Copy JSON", systemImage: "doc.on.clipboard", action: onCopy)
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .controlSize(.mini)
            Spacer()
            Text("\(count) tracked")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
#endif
