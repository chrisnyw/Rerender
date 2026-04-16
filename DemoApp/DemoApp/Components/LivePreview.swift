//
//  LivePreview.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI

struct LivePreview: View {
    let text: String
    let scale: Double
    let bumps: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Live preview", systemImage: "eye")
                .font(.caption.bold())
                .foregroundStyle(.green)

            Text(text.isEmpty ? "—" : "Hello, \(text)")
                .font(.system(size: 16 * scale, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity, alignment: .leading)

            Text("Bumped \(bumps) times")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .background(.green.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
    }
}
