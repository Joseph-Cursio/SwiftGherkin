import Foundation
import Gherkin

/// What the small project's steps were given, kept after their scenarios end so that a feature can look at it.
final class GivenLog: @unchecked Sendable {
    private let lock = NSLock()
    private var contexts: [StepContext] = []

    var all: [StepContext] {
        lock.withLock { contexts }
    }

    func add(_ context: StepContext) {
        lock.withLock { contexts.append(context) }
    }
}
