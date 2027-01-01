import Foundation
import Gherkin
import GherkinTesting

/// The steps of Specs/Features. Specs/STEPS.md says what each means to a reader.
enum GherkinSteps {
    static func registry() throws -> StepRegistry<SpecWorld> {
        var registry = StepRegistry<SpecWorld>()
        try defineSetup(in: &registry)
        try defineRuns(in: &registry)
        try defineResults(in: &registry)
        try defineMessages(in: &registry)
        try defineSteps(in: &registry)
        try definePackages(in: &registry)
        return registry
    }

    /// The rows of `context`'s table under its header, which must be `columns`.
    static func rows(of context: StepContext, under columns: [String]) throws -> [[String]] {
        let table = try context.dataTable()
        try expectEqual(table.header ?? [], columns, what: "The table's header")
        return Array(table.rows.dropFirst())
    }

    /// The value of `context`'s parameter at `index`, as text.
    static func text(_ context: StepContext, _ index: Int = 0) throws -> String {
        guard context.arguments.indices.contains(index) else {
            throw StepFailure("The phrase has no parameter \(index + 1).")
        }
        return context.arguments[index].text
    }

    private static func defineSetup(in registry: inout StepRegistry<SpecWorld>) throws {
        try registry.define("the step definitions:") { world, context in
            world.definitions = try rows(of: context, under: ["phrase", "what it does"]).map { row in
                guard let action = BasketAction(rawValue: row[1]) else {
                    let known = BasketAction.allCases.map { "  " + $0.rawValue }.joined(separator: "\n")
                    throw StepFailure("\"\(row[1])\" isn't one of:\n\(known)")
                }
                return MySpecs.Definition(phrase: row[0], action: action)
            }
        }
        try registry.define("the file {string}:") { world, context in
            try world.write(try context.docString().content, to: "Features/" + text(context))
        }
        try registry.define("a folder with no feature files") { world, _ in
            try world.write("Ideas for features.", to: "Features/notes.txt")
        }
        try registry.define("a folder that isn't there") { world, _ in
            try expect(
                !FileManager.default.fileExists(atPath: world.features.path),
                "The folder is there, so a step before this one wrote to it."
            )
        }
    }

    private static func defineRuns(in registry: inout StepRegistry<SpecWorld>) throws {
        try registry.define("the tests run") { world, _ in
            try await world.runTests(checkingFiles: true)
        }
        try registry.define("the tests run, without the README's test that every file parses") { world, _ in
            try await world.runTests(checkingFiles: false)
        }
    }
}
