import Foundation
import Testing

/// The issues that Swift Testing was given, in order, with where each is shown.
final class IssueLog: @unchecked Sendable {
    /// An issue: the file and line it is shown at, and what it says.
    struct Entry {
        let file: String
        let line: Int
        let message: String
    }

    private let lock = NSLock()
    private var entries: [Entry] = []

    var all: [Entry] {
        lock.withLock { entries }
    }

    func add(_ issue: Issue) {
        let comments = issue.comments.map(\.rawValue).joined(separator: "\n")
        let entry = Entry(
            file: issue.sourceLocation?.fileName ?? "",
            line: issue.sourceLocation?.line ?? 0,
            message: comments.isEmpty ? "\(issue)" : comments
        )
        lock.withLock { entries.append(entry) }
    }
}
