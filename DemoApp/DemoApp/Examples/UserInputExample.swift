//
//  UserInputExample.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct UserInputExample: View {
    @Environment(RerenderStore.self) private var rerenderStore
    @State private var displayName: String = "Chris"
    @State private var fontScale: Double = 1.0
    @State private var bumpCount: Int = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Type, drag, tap. The TextField, Slider, and Button all bind to `@State` on this parent — so every keystroke and every slider sample re-runs the parent body. Watch the static reference cards below tick up too, even though their inputs never change.")
                    .font(.callout)
                    .foregroundStyle(.secondary)

                ControlsCard(
                    displayName: $displayName,
                    fontScale: $fontScale,
                    bumpCount: $bumpCount
                )
                .rerender("UserInput/Controls")

                LivePreview(text: displayName, scale: fontScale, bumps: bumpCount)
                    .rerender("UserInput/Preview")

                Divider().padding(.vertical, 4)

                Text("Static reference (no inputs)")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)

                StaticInfoCard(title: "Privacy", detail: "We don't collect any data.")
                    .rerender("UserInput/Static/Privacy")
                StaticInfoCard(title: "Terms", detail: "Standard terms apply.")
                    .rerender("UserInput/Static/Terms")
                StaticInfoCard(title: "Support", detail: "support@example.com")
                    .rerender("UserInput/Static/Support")
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("User input")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { rerenderStore.reset() }
    }
}
