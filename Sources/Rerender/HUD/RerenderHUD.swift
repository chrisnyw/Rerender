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
    /// one, this modifier is a no-op. The user can drag the HUD by its
    /// header and it will snap to the nearest of the four screen corners
    /// on release. Tap the chevron in the header to collapse to a
    /// title-only strip.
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
            content.overlay {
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
        } else {
            content
        }
        #else
        content
        #endif
    }
}
