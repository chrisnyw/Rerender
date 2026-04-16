//
//  HUDPanel.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
import SwiftUI

let rerenderHUDCoordSpace = "RerenderHUDContainer"

struct HUDPanel: View {
    let store: RerenderStore
    let containerSize: CGSize
    @State private var corner: HUDCorner
    @State private var dragOffset: CGSize = .zero
    @State private var isExpanded: Bool = true

    init(store: RerenderStore, containerSize: CGSize, initialCorner: HUDCorner) {
        self.store = store
        self.containerSize = containerSize
        self._corner = State(initialValue: initialCorner)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HUDHeader(isExpanded: $isExpanded)
                .contentShape(Rectangle())
                .simultaneousGesture(dragGesture)
            if isExpanded {
                Divider()
                HUDList(store: store)
                HUDFooter(count: store.stats.count) {
                    store.reset()
                }
            }
        }
        .padding(10)
        .background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(.white.opacity(0.15))
        }
        .frame(width: 280)
        .font(.system(.caption, design: .monospaced))
        .shadow(radius: 6)
        .offset(dragOffset)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: corner.alignment)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 10, coordinateSpace: .named(rerenderHUDCoordSpace))
            .onChanged { value in
                dragOffset = value.translation
            }
            .onEnded(handleDragEnd)
    }

    private func handleDragEnd(value: DragGesture.Value) {
        withAnimation(.snappy) {
            corner = HUDCorner.nearest(to: value.location, in: containerSize)
            dragOffset = .zero
        }
    }
}
#endif
