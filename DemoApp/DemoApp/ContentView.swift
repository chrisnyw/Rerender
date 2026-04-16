//
//  ContentView.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI
import Rerender

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                Section {
                    ExampleLink(
                        title: "Wasteful dashboard",
                        summary: "Parent body reads `ticker.tick`. Every sibling re-evaluates on every tick."
                    ) {
                        WastefulExample()
                    }
                    ExampleLink(
                        title: "Optimized dashboard",
                        summary: "Same UI, but the tick read is pushed down to leaves. Only leaves invalidate."
                    ) {
                        OptimizedExample()
                    }
                } header: {
                    Text("Core lesson")
                } footer: {
                    Text("Identical UIs with wildly different rerender counts.")
                }

                Section {
                    ExampleLink(
                        title: "User input — wasteful",
                        summary: "TextField, Slider, and Button at the parent — every keystroke re-renders everything below, including static cards."
                    ) {
                        UserInputExample()
                    }
                    ExampleLink(
                        title: "User input — isolated",
                        summary: "Same controls, but wrapped in a leaf view that owns its own @State. Static cards stay at 1×."
                    ) {
                        UserInputIsolatedExample()
                    }
                } header: {
                    Text("User input")
                } footer: {
                    Text("The same lesson, but the state comes from a TextField, Slider, and Button instead of a timer.")
                }

                Section {
                    ExampleLink(
                        title: "Isolated regions",
                        summary: "A live timer region and a static list of cards on the same screen — only the live region re-renders."
                    ) {
                        IsolatedRegionsExample()
                    }
                    ExampleLink(
                        title: "Live feed",
                        summary: "Eight-row feed where only three rows subscribe to the ticker. The other five stay at 1× forever."
                    ) {
                        LiveRowsExample()
                    }
                } header: {
                    Text("Isolation patterns")
                } footer: {
                    Text("Single screens where live and static regions coexist and re-render independently.")
                }
            }
            .navigationTitle("Rerender")
        }
        .rerenderHUD()
    }
}
