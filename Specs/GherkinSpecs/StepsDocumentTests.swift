import Foundation
import Testing

/// Specs/STEPS.md is what someone reads before writing a scenario, so it has to list the steps there are.
struct StepsDocumentTests {
    /// The phrase of each row of the document's tables, which is in backticks in the first column.
    private static func phrases(in document: String) -> [String] {
        document.split(separator: "\n").compactMap { line in
            line.hasPrefix("| `") ? line.dropFirst(3).split(separator: "`").first.map(String.init) : nil
        }
    }

    @Test
    func itListsEveryStepOnceAndNoOther() throws {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("STEPS.md")
        let listed = try Self.phrases(in: String(contentsOf: file, encoding: .utf8))
        let defined = try GherkinSteps.registry().definitions.map(\.expression.source)
        #expect(listed.count == Set(listed).count, "STEPS.md lists a step twice")
        #expect(Set(defined).subtracting(listed).isEmpty, "Defined, but not in STEPS.md")
        #expect(Set(listed).subtracting(defined).isEmpty, "In STEPS.md, but not defined")
    }
}
