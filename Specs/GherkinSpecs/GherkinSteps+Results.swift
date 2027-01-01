import Foundation
import Gherkin
import GherkinTesting

/// What running the small project's tests gave.
extension GherkinSteps {
    /// How a test case ended, in the words the features use.
    private static func words(for verdict: ScenarioVerdict) -> String {
        switch verdict {
        case .passed: "passed"
        case .failed: "failed"
        case .expectedFailure: "failed, as expected"
        }
    }

    static func defineResults(in registry: inout StepRegistry<SpecWorld>) throws {
        try registry.define("the test cases are:") { world, context in
            let header = ["test case", "result"]
            let expected = try rows(of: context, under: header)
            let actual = try world.finishedRun().verdicts.map { [$0.scenario.testDescription, words(for: $0.verdict)] }
            try expectEqual(rows: actual, expected, what: "The test cases", header: header)
        }
        try registry.define("there are no test cases") { world, _ in
            try expectEqual(
                try world.finishedRun().verdicts.map(\.scenario.testDescription),
                [],
                what: "The test cases"
            )
        }
        try registry.define("the tests report no problem") { world, _ in
            let problems = try world.finishedRun().problems.map { "\($0.file):\($0.line): \($0.message)" }
            try expect(problems.isEmpty, "The tests report:\n" + problems.joined(separator: "\n"))
        }
        try registry.define("the tests report a problem at:") { world, context in
            let header = ["file", "line", "the message mentions"]
            let expected = try rows(of: context, under: header)
            let problems = try world.finishedRun().problems
            try expectEqual(
                rows: problems.map { [$0.file, String($0.line)] },
                expected.map { Array($0.prefix(2)) },
                what: "Where the problems are",
                header: Array(header.prefix(2))
            )
            for (problem, row) in zip(problems, expected) {
                try expect(
                    problem.message.contains(row[2]),
                    "The message at line \(problem.line) doesn't mention \"\(row[2])\":\n\(problem.message)"
                )
            }
        }
    }

    static func defineMessages(in registry: inout StepRegistry<SpecWorld>) throws {
        try registry.define("the one problem's message is:") { world, context in
            let messages = try world.finishedRun().problems.map(\.message)
            try expectEqual(messages, [try context.docString().content], what: "The messages")
        }
        try registry.define("the phrases to start from are:") { world, context in
            let header = ["step", "phrase"]
            let expected = try rows(of: context, under: header)
            let undefined = try world.finishedRun().results.compactMap(\.failure).filter { $0.status == .undefined }
            try expectEqual(
                rows: try undefined.map { [$0.step.text, try phrase(suggestedFor: $0.step)] },
                expected,
                what: "The phrases to start from",
                header: header
            )
        }
    }

    /// The phrase in the definition suggested for `step`, as it is once Swift has read the string.
    private static func phrase(suggestedFor step: PickleStep) throws -> String {
        let snippet = StepRegistry<Basket>.snippet(for: step)
        let start = "try registry.define(\""
        guard snippet.hasPrefix(start), let end = snippet.range(of: "\") { world, context in") else {
            throw StepFailure("The suggestion isn't a definition:\n\(snippet)")
        }
        var phrase = ""
        var characters = snippet[..<end.lowerBound].dropFirst(start.count).makeIterator()
        while let character = characters.next() {
            phrase.append(character == "\\" ? characters.next() ?? character : character)
        }
        return phrase
    }

    static func defineSteps(in registry: inout StepRegistry<SpecWorld>) throws {
        try registry.define("the steps went:") { world, context in
            let header = ["step", "result"]
            let expected = try rows(of: context, under: header)
            let actual = try world.finishedRun().results.flatMap(\.steps).map { [$0.step.text, words(for: $0.status)] }
            try expectEqual(rows: actual, expected, what: "The steps", header: header)
        }
        try registry.define("the steps were given:") { world, context in
            let header = ["parameter", "value"]
            let expected = try rows(of: context, under: header)
            let actual = try world.finishedRun().given.flatMap(\.arguments).map { [kind(of: $0), $0.text] }
            try expectEqual(rows: actual, expected, what: "What the steps were given", header: header)
        }
        // A text is compared with a table, and a table with a text, as the library reads both sides: a mistake in how
        // it reads one would otherwise be in what the feature expects too.
        try registry.define("the step was given the lines:") { world, context in
            let texts = try world.finishedRun().given.compactMap(\.step.docString?.content)
            try expectEqual(texts.count, 1, what: "The number of texts given to a step")
            let lines = texts[0].components(separatedBy: "\n").map { ["\"\($0)\""] }
            try expectEqual(rows: lines, try context.dataTable().rows, what: "The text")
        }
        try registry.define("the step was given a table with the rows:") { world, context in
            let tables = try world.finishedRun().given.compactMap(\.step.dataTable)
            try expectEqual(tables.count, 1, what: "The number of tables given to a step")
            let rows = tables[0].rows.map { $0.joined(separator: ", ") }
            try expectEqual(rows.joined(separator: "\n"), try context.docString().content, what: "The table")
        }
    }

    private static func words(for status: StepStatus) -> String {
        switch status {
        case .passed: "passed"
        case .failed: "failed"
        case .undefined: "has no definition"
        case .ambiguous: "has two definitions"
        case .skipped: "didn't run"
        }
    }

    private static func kind(of value: ParameterValue) -> String {
        switch value {
        case .int: "{int}"
        case .float: "{float}"
        case .word: "{word}"
        case .string: "{string}"
        }
    }
}
