import Gherkin

/// What a scenario's run comes to, worked out apart from recording it, so that it can be tested.
public enum ScenarioVerdict: Sendable, Hashable {
    case passed
    /// An issue to record at `line` of the feature file.
    case failed(message: String, line: Int)
    /// A `@wip` scenario that didn't pass, as expected: the issue to record, as a known one, at `line`.
    case expectedFailure(message: String, line: Int)

    /// What `result`, the run of `scenario`, comes to. A failure is placed at the line of the step that stopped it,
    /// or at the scenario's own line when it has no steps or is a `@wip` one that passes. A step no definition
    /// matches is told to be added to `addStepsTo`, such as `Specs/MySteps.swift`, with a snippet to start from.
    public init(of result: ScenarioResult, for scenario: FeatureScenario, addStepsTo: String) {
        let problem: (message: String, line: Int)?
        if result.hasNoSteps {
            problem = (
                "This scenario has no steps, so it checks nothing. Is a keyword in lower case, or missing its colon?",
                scenario.pickle.line
            )
        } else if let failure = result.failure {
            let step = failure.step
            problem = (
                "Step: \(step.keyword)\(step.text) (line \(step.line))\n"
                    + Self.explanation(of: failure, addStepsTo: addStepsTo),
                step.line
            )
        } else {
            problem = nil
        }
        switch (problem, scenario.isWorkInProgress) {
        case (nil, false):
            self = .passed

        case (nil, true):
            self = .failed(
                message: "\(scenario.testDescription)\nIt passes now: take @wip off.",
                line: scenario.pickle.line
            )

        case let (problem?, false):
            self = .failed(message: "\(scenario.testDescription)\n\(problem.message)", line: problem.line)

        case let (problem?, true):
            self = .expectedFailure(message: "\(scenario.testDescription)\n\(problem.message)", line: problem.line)
        }
    }

    private static func explanation(of failure: StepResult, addStepsTo: String) -> String {
        switch failure.status {
        case let .failed(message):
            return message

        case .undefined:
            return "No step definition matches it. Add one to \(addStepsTo):\n"
                + StepRegistry<Void>.snippet(for: failure.step)

        case let .ambiguous(candidates):
            return "More than one step definition matches it:\n" + candidates.map { "  " + $0 }.joined(separator: "\n")

        case .passed, .skipped:
            return "It didn't run."
        }
    }
}
