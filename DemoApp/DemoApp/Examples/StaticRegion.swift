//
//  StaticRegion.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct StaticRegion: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Static", systemImage: "square.stack.3d.up")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            StaticAccountCard(name: "Chris Ng", email: "chris@example.com", handle: "@cng")
                .rerender("Isolated/Account/Chris")

            StaticAccountCard(name: "Sarah Lee", email: "sarah@example.com", handle: "@sarahlee")
                .rerender("Isolated/Account/Sarah")

            StaticAccountCard(name: "Noah Park", email: "noah@example.com", handle: "@np")
                .rerender("Isolated/Account/Noah")
        }
        .padding(16)
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct StaticAccountCard: View {
    let name: String
    let email: String
    let handle: String

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(.secondary.opacity(0.3))
                .frame(width: 36, height: 36)
                .overlay {
                    Text(initials)
                        .font(.caption.bold())
                }
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.subheadline.bold())
                Text(email).font(.caption).foregroundStyle(.secondary)
                Text(handle).font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 10))
    }

    private var initials: String {
        name.split(separator: " ").compactMap(\.first).map(String.init).joined()
    }
}
