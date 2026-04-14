import SwiftUI

public extension View {
    func rerenderHUD(alignment: Alignment = .topTrailing) -> some View {
        modifier(RerenderHUDModifier(alignment: alignment))
    }
}

struct RerenderHUDModifier: ViewModifier {
    let alignment: Alignment

    func body(content: Content) -> some View {
        #if DEBUG
        content.overlay {
            GeometryReader { proxy in
                HUDPanel(
                    containerSize: proxy.size,
                    initialCorner: HUDCorner(alignment: alignment)
                )
            }
            .padding(8)
            .coordinateSpace(.named(rerenderHUDCoordSpace))
        }
        #else
        content
        #endif
    }
}
