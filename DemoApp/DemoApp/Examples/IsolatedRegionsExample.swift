//
//  IsolatedRegionsExample.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct IsolatedRegionsExample: View {
    @Environment(RerenderStore.self) private var rerenderStore
    @State private var ticker = Ticker()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Top region reads `ticker.tick` and re-renders twice a second. Bottom region never reads the ticker and stays pinned at 1× forever.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)

                LiveRegion(ticker: ticker)
                StaticRegion()
            }
            .padding(20)
        }
        .navigationTitle("Isolated regions")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
        .task { await ticker.run() }
    }
}
