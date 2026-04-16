//
//  DemoAppApp.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

@main
struct DemoAppApp: App {
    @State private var rerenderStore = RerenderStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(rerenderStore)
        }
    }
}
