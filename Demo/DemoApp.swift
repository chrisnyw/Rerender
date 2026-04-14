import SwiftUI

@main
struct RerenderDemoApp: App {
    var body: some Scene {
        WindowGroup("Rerender Demo") {
            ContentView()
                .frame(minWidth: 720, minHeight: 560)
        }
    }
}
