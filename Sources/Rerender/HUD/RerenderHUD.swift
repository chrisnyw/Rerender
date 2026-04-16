//
//  RerenderHUD.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI

public extension View {
    /// Overlays the attached view with the Rerender HUD — a draggable,
    /// collapsible panel listing every ``rerender(_:file:line:)``-wrapped
    /// view with its body re-evaluation count and the reason for the
    /// most recent re-render.
    ///
    ///     RootView()
    ///         .environment(rerenderStore)
    ///         .rerenderHUD()
    ///
    /// Requires a ``RerenderStore`` in the SwiftUI environment — without
    /// one, this modifier is a no-op. On iOS the HUD renders in a
    /// separate `UIWindow` above the navigation bar so taps never leak
    /// to toolbar buttons. On macOS it falls back to a SwiftUI overlay.
    ///
    /// In release builds this call expands to a no-op.
    ///
    /// - Parameter alignment: The corner the HUD initially anchors to.
    ///   Only the four corners (`.topLeading`, `.topTrailing`,
    ///   `.bottomLeading`, `.bottomTrailing`) are honored; anything else
    ///   falls back to `.topTrailing`. Defaults to `.topTrailing`.
    func rerenderHUD(alignment: Alignment = .topTrailing) -> some View {
        modifier(RerenderHUDModifier(alignment: alignment))
    }
}

struct RerenderHUDModifier: ViewModifier {
    @Environment(RerenderStore.self) private var store: RerenderStore?
    let alignment: Alignment

    func body(content: Content) -> some View {
        #if DEBUG
        if let store {
            content
                .overlayPreferenceValue(RerenderFrameKey.self) { frames in
                    PulseBorderOverlay(store: store, frames: frames)
                }
                #if canImport(UIKit)
                .background {
                    HUDWindowBridge(store: store, alignment: alignment)
                }
                #else
                .overlay {
                    GeometryReader { proxy in
                        HUDPanel(
                            store: store,
                            containerSize: proxy.size,
                            initialCorner: HUDCorner(alignment: alignment)
                        )
                    }
                    .padding(8)
                    .coordinateSpace(.named(rerenderHUDCoordSpace))
                }
                #endif
        } else {
            content
        }
        #else
        content
        #endif
    }
}

#if DEBUG
struct PulseBorderOverlay: View {
    let store: RerenderStore
    let frames: [ViewKey: Anchor<CGRect>]

    var body: some View {
        if let key = store.highlightedKey, let anchor = frames[key] {
            GeometryReader { proxy in
                let rect = proxy[anchor]
                PulseBorder(rect: rect)
            }
            .allowsHitTesting(false)
        }
    }
}

struct PulseBorder: View {
    let rect: CGRect
    @State private var opacity: Double = 1.0

    var body: some View {
        RoundedRectangle(cornerRadius: 4)
            .strokeBorder(.red, lineWidth: 3)
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
            .opacity(opacity)
            .onAppear {
                opacity = 1.0
                withAnimation(.easeOut(duration: 1.0)) {
                    opacity = 0
                }
            }
    }
}
#endif
