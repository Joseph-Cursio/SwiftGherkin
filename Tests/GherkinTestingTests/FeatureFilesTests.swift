import Foundation
import Gherkin
import GherkinTesting
import Testing

/// Finding, parsing and naming the scenarios of a folder of feature files.
struct FeatureFilesTests {
    /// A new folder holding `files`, by path under it, removed when `body` returns.
    private static func withFolder(
        _ files: [String: String],
        _ body: (URL) throws -> Void
    ) throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("FeatureFilesTests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        for (path, text) in files {
            let url = folder.appendingPathComponent(path)
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try text.write(to: url, atomically: true, encoding: .utf8)
        }
        try body(folder)
    }

    @Test
    func theScenariosOfEveryFeatureUnderTheFolderAreFoundInPathOrder() throws {
        try Self.withFolder([
            "b.feature": "Feature: B\n  Scenario: B1\n    Given b\n",
            "sub/a.feature": "Feature: A\n  Scenario: A1\n    Given a\n  Scenario: A2\n    Given a\n",
            "notes.txt": "Feature: Not one\n  Scenario: N\n    Given n\n",
        ]) { folder in
            let files = FeatureFiles(directory: folder)
            #expect(files.errors.isEmpty)
            #expect(files.parsed.count == 2)
            #expect(files.scenarios.map(\.pickle.name) == ["B1", "A1", "A2"])
            #expect(files.scenarios.map(\.pickle.uri) == ["b.feature", "sub/a.feature", "sub/a.feature"])
        }
    }

    @Test
    func anOutlineGivesAScenarioForEachExampleRow() throws {
        let feature = """
            Feature: F
              Scenario Outline: <n> is small
                Given <n>

                Examples:
                  | n |
                  | 1 |
                  | 2 |
            """
        try Self.withFolder(["f.feature": feature]) { folder in
            let scenarios = FeatureFiles(directory: folder).scenarios
            #expect(scenarios.map(\.testDescription) == ["f.feature:7 1 is small", "f.feature:8 2 is small"])
        }
    }

    /// They would fail to parse: an editor's lock file, a copy's AppleDouble file, and a folder.
    @Test
    func hiddenFilesAndFoldersAreLeftOut() throws {
        try Self.withFolder([
            "a.feature": "Feature: A\n  Scenario: S\n    Given a\n",
            "._a.feature": "\u{0}\u{5}\u{16}\u{7}",
            ".hidden/b.feature": "Not a feature",
            "folder.feature/c.feature": "Feature: C\n  Scenario: S\n    Given c\n",
        ]) { folder in
            let files = FeatureFiles(directory: folder)
            #expect(files.errors.isEmpty)
            #expect(files.scenarios.map(\.pickle.uri) == ["a.feature", "folder.feature/c.feature"])
        }
    }

    /// Left out, it would run none of its scenarios and read as passing.
    @Test
    func aFileThatDoesNotParseIsAnErrorAtItsLine() throws {
        try Self.withFolder([
            "good.feature": "Feature: G\n  Scenario: S\n    Given g\n",
            "bad.feature": "Feature: B\n  Scenario: S\n    Given b\n  Nonsense here\n",
        ]) { folder in
            let files = FeatureFiles(directory: folder)
            #expect(files.scenarios.map(\.pickle.name) == ["S"])
            let error = try #require(files.errors.first)
            #expect(files.errors.count == 1)
            #expect(error.filePath.hasSuffix("/bad.feature"))
            #expect(error.line == 4)
        }
    }

    @Test
    func aFolderThatIsNotThereIsAnError() {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("NoSuchFolder-\(UUID().uuidString)")
        let files = FeatureFiles(directory: folder)
        #expect(files.scenarios.isEmpty)
        let expected = FeatureFileError(filePath: folder.path, line: 1, message: "The folder can't be read.")
        #expect(files.errors == [expected])
    }

    /// So that Xcode shows an issue in a feature file under the test target that runs it.
    @Test
    func theScenariosTakeTheCallersModule() throws {
        try Self.withFolder(["f.feature": "Feature: F\n  Scenario: S\n    Given g\n"]) { folder in
            let files = FeatureFiles(directory: folder)
            #expect(files.module == "GherkinTestingTests")
            let scenario = try #require(files.scenarios.first)
            #expect(scenario.module == "GherkinTestingTests")
            #expect(scenario.sourceLocation(line: 3).fileID == "GherkinTestingTests/f.feature")
            #expect(scenario.filePath == folder.appendingPathComponent("f.feature").path)
        }
    }
}
