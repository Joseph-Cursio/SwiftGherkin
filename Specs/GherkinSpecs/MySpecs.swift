import Foundation
import Gherkin
import GherkinTesting
import Testing

/// The small project whose features the scenarios run, with the test target that the README describes: `MySpecs`.
/// Its tests run inside the scenario's own, and what they report is collected rather than failing it.
struct MySpecs {
    /// A step definition: a phrase, and what it does.
    struct Definition {
        let phrase: String
        let action: BasketAction
    }

    /// What running the tests came to.
    struct Run {
        var verdicts: [(scenario: FeatureScenario, verdict: ScenarioVerdict)] = []
        var results: [ScenarioResult] = []
        /// What failed the tests. The known failure of a `@wip` scenario isn't among them.
        var problems: [IssueLog.Entry] = []
        var given: [StepContext] = []
    }

    let features: URL
    let definitions: [Definition]

    /// `line` of `file`, as an issue there is shown.
    static func location(_ file: String, line: Int) -> SourceLocation {
        SourceLocation(fileID: "MySpecs/\(file)", filePath: "/MySpecs/\(file)", line: line, column: 1)
    }

    /// The README's two tests: one that reports the files that can't be read, if `checkingFiles`, and one that runs
    /// every scenario.
    func run(checkingFiles: Bool) async throws -> Run {
        let files = FeatureFiles(directory: features, fileID: "MySpecs/FeatureSpecs.swift")
        let given = GivenLog()
        let runner = ScenarioRunner(registry: try registry()) { Basket(given: given) }
        let issues = IssueLog()
        var run = Run()
        await withKnownIssue("Reported by the small project in this scenario.", isIntermittent: true) {
            if checkingFiles {
                files.recordErrors(sourceLocation: Self.location("FeatureSpecs.swift", line: 1))
            }
            for scenario in files.scenarios {
                let result = await runner.run(scenario.pickle)
                let verdict = ScenarioVerdict(of: result, for: scenario, addStepsTo: "MySteps.swift")
                run.results.append(result)
                run.verdicts.append((scenario, verdict))
                scenario.record(result, addStepsTo: "MySteps.swift")
            }
        } matching: { issue in
            issues.add(issue)
            return true
        }
        run.problems = issues.all
        run.given = given.all
        return run
    }

    /// The step definitions, each on a line of its own in a file called MySteps.swift.
    private func registry() throws -> StepRegistry<Basket> {
        var registry = StepRegistry<Basket>()
        for (index, definition) in definitions.enumerated() {
            let action = definition.action
            try registry.define(definition.phrase, fileID: "MySteps.swift", line: index + 1) { basket, context in
                try action.run(in: basket, context, line: index + 1)
            }
        }
        return registry
    }
}
