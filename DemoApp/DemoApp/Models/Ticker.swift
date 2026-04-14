import Foundation
import Observation

@MainActor
@Observable
final class Ticker {
    var tick: Int = 0

    func run(intervalMillis: Int = 500) async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(intervalMillis))
            tick &+= 1
        }
    }
}
