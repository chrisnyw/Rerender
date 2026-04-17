//
//  UserInputIsolatedExample.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct UserInputIsolatedExample: View {
    @Environment(RerenderStore.self) private var rerenderStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Same screen as 'User input — wasteful', but the TextField, Slider, Button, and live preview now live inside `IsolatedInputCluster`, a leaf view that owns its own `@State`. The outer body never reads or owns those values — so it never re-runs, and the static reference cards stay pinned at 1× forever.")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                IsolatedInputCluster()

                Divider().padding(.vertical, 4)

                Text("Static reference (no inputs)")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                StaticInfoCard(title: "Privacy", detail: "We don't collect any data.")
                    .rerender("UserInputIsolated/Static/Privacy")
                StaticInfoCard(title: "Terms", detail: "Standard terms apply.")
                    .rerender("UserInputIsolated/Static/Terms")
                StaticInfoCard(title: "Support", detail: "support@example.com")
                    .rerender("UserInputIsolated/Static/Support")
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("User input — isolated")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
    }
}

private struct IsolatedInputCluster: View {
    @State private var displayName: String = "Chris"
    @State private var fontScale: Double = 1.0
    @State private var bumpCount: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ControlsCard(
                displayName: $displayName,
                fontScale: $fontScale,
                bumpCount: $bumpCount
            )
            .rerender("UserInputIsolated/Controls")

            LivePreview(text: displayName, scale: fontScale, bumps: bumpCount)
                .rerender("UserInputIsolated/Preview")
        }
    }
}
