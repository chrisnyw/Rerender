//
//  HUDWindow.swift
//  Rerender
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

#if DEBUG
#if canImport(UIKit)
import SwiftUI
import UIKit

final class PassthroughWindow: UIWindow {
    var hudFrame: CGRect = .zero

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard hudFrame.contains(point) else { return nil }
        return super.hitTest(point, with: event)
    }
}

final class WindowAnchorView: UIView {
    var onAttach: ((UIWindowScene) -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if let scene = window?.windowScene {
            onAttach?(scene)
            onAttach = nil
        }
    }
}

struct HUDWindowBridge: UIViewRepresentable {
    let store: RerenderStore
    let alignment: Alignment

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WindowAnchorView {
        let anchor = WindowAnchorView()
        anchor.isHidden = true
        let coordinator = context.coordinator
        anchor.onAttach = { scene in
            coordinator.createWindowIfNeeded(
                scene: scene,
                store: store,
                alignment: alignment
            )
        }
        return anchor
    }

    func updateUIView(_ uiView: WindowAnchorView, context: Context) {
        if context.coordinator.window == nil,
           let scene = uiView.window?.windowScene {
            context.coordinator.createWindowIfNeeded(
                scene: scene,
                store: store,
                alignment: alignment
            )
        }
        context.coordinator.hosting?.rootView = HUDContent(
            store: store,
            alignment: alignment
        ) { frame in
            context.coordinator.window?.hudFrame = frame
        }
    }

    static func dismantleUIView(_ uiView: WindowAnchorView, coordinator: Coordinator) {
        coordinator.window?.isHidden = true
        coordinator.window = nil
        coordinator.hosting = nil
    }

    class Coordinator {
        var window: PassthroughWindow?
        var hosting: UIHostingController<HUDContent>?

        func createWindowIfNeeded(
            scene: UIWindowScene,
            store: RerenderStore,
            alignment: Alignment
        ) {
            guard window == nil else { return }

            let win = PassthroughWindow(windowScene: scene)
            win.windowLevel = .statusBar + 1
            win.backgroundColor = .clear
            win.isUserInteractionEnabled = true

            let content = HUDContent(store: store, alignment: alignment) { [weak win] frame in
                win?.hudFrame = frame
            }
            let host = UIHostingController(rootView: content)
            host.view.backgroundColor = .clear
            win.rootViewController = host
            win.isHidden = false

            window = win
            hosting = host
        }
    }
}

struct HUDContent: View {
    let store: RerenderStore
    let alignment: Alignment
    var onPanelFrameChange: ((CGRect) -> Void)?

    var body: some View {
        GeometryReader { proxy in
            HUDPanel(
                store: store,
                containerSize: proxy.size,
                initialCorner: HUDCorner(alignment: alignment),
                onFrameChange: onPanelFrameChange
            )
        }
        .padding(8)
        .coordinateSpace(.named(rerenderHUDCoordSpace))
    }
}
#endif
#endif
