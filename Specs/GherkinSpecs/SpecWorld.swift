import Foundation
import Gherkin

/// The state one scenario builds up: the small project's files and step definitions, and what running them gave.
final class SpecWorld {
    /// A folder of the scenario's own, removed with it.
    let folder: URL
    var definitions: [MySpecs.Definition] = []
    private var run: MySpecs.Run?
    /// The packages that Swift Package Manager found, by name.
    var packages: Set<String>?

    /// Where the small project's feature files are.
    var features: URL {
        folder.appendingPathComponent("Features")
    }

    init() {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("GherkinSpecs-\(UUID().uuidString)")
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    /// Writes `text` to `path` under the scenario's folder.
    func write(_ text: String, to path: String) throws {
        let file = folder.appendingPathComponent(path)
        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try text.write(to: file, atomically: true, encoding: .utf8)
    }

    func runTests(checkingFiles: Bool) async throws {
        run = try await MySpecs(features: features, definitions: definitions).run(checkingFiles: checkingFiles)
    }

    /// What the tests gave, or a failure if the scenario didn't run them.
    func finishedRun() throws -> MySpecs.Run {
        guard let run else {
            throw StepFailure("No step before this one runs the tests.")
        }
        return run
    }
}
