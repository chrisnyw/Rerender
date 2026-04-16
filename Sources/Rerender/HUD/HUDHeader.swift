//
//  HUDHeader.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
import SwiftUI

struct HUDHeader: View {
    @Binding var isExpanded: Bool

    var body: some View {
        HStack {
            Image(systemName: "gauge.with.dots.needle.bottom.50percent")
                .accessibilityHidden(true)
            Text("Rerender")
                .font(.caption.bold())
            Spacer()
            Button(
                isExpanded ? "Collapse HUD" : "Expand HUD",
                systemImage: isExpanded ? "chevron.up" : "chevron.down",
                action: toggleExpansion
            )
            .labelStyle(.iconOnly)
            .buttonStyle(.plain)
        }
    }

    private func toggleExpansion() {
        withAnimation(.snappy) { isExpanded.toggle() }
    }
}
#endif
