import Foundation
import Observation

@MainActor
@Observable
final class Ticker {
    var tick: Int = 0

    @ObservationIgnored
    nonisolated(unsafe) private var task: Task<Void, Never>?

    init(intervalMillis: Int = 500) {
        task = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(intervalMillis))
                self?.tick &+= 1
            }
        }
    }

    deinit {
        task?.cancel()
    }
}
