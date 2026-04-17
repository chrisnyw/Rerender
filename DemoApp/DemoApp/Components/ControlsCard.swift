//
//  ControlsCard.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI

struct ControlsCard: View {
    @Binding var displayName: String
    @Binding var fontScale: Double
    @Binding var bumpCount: Int
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Controls", systemImage: "slider.horizontal.3")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 4) {
                Text("Display name")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                TextField("Your name", text: $displayName)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled(true)
                    .focused($isTextFieldFocused)
                    .onSubmit { isTextFieldFocused = false }
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Font scale")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text(fontScale, format: .number.precision(.fractionLength(2)))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Slider(value: $fontScale, in: 0.5...2.0)
            }

            HStack {
                Button("Bump", systemImage: "plus.circle", action: bump)
                    .buttonStyle(.borderedProminent)
                Spacer()
                Text("\(bumpCount) bumps")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }

    private func bump() {
        bumpCount += 1
    }
}
