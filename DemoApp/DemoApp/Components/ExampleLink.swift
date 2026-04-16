//
//  ExampleLink.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI

struct ExampleLink<Destination: View>: View {
    let title: String
    let summary: String
    @ViewBuilder let destination: Destination

    var body: some View {
        NavigationLink {
            destination
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 4)
        }
    }
}
