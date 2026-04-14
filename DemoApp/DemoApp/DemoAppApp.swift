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
