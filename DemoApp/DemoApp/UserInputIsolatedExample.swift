import SwiftUI
import Rerender

struct UserInputIsolatedExample: View {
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
        .navigationTitle("User input — isolated")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { RerenderStore.shared.reset() }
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

private struct ControlsCard: View {
    @Binding var displayName: String
    @Binding var fontScale: Double
    @Binding var bumpCount: Int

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

private struct LivePreview: View {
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

private struct StaticInfoCard: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline.bold())
            Text(detail).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }
}
