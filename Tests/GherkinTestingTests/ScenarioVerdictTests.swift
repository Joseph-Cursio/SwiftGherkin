import Gherkin
import GherkinTesting
import Testing

/// How a scenario's run is reported.
struct ScenarioVerdictTests {
    private static func scenario(_ source: String) throws -> FeatureScenario {
        let pickle = try #require(PickleCompiler.compile(GherkinParser.parse(source, uri: "v.feature")).first)
        return FeatureScenario(pickle: pickle, filePath: "/specs/v.feature", module: "MySpecs")
    }

    /// A result in which each of `scenario`'s steps went as `statuses` say.
    private static func result(of scenario: FeatureScenario, _ statuses: [StepStatus]) -> ScenarioResult {
        ScenarioResult(
            pickle: scenario.pickle,
            steps: zip(scenario.pickle.steps, statuses).map { StepResult(step: $0, status: $1) }
        )
    }

    private static func verdict(_ statuses: [StepStatus], for scenario: FeatureScenario) -> ScenarioVerdict {
        ScenarioVerdict(of: result(of: scenario, statuses), for: scenario, addStepsTo: "Specs/MySteps.swift")
    }

    @Test
    func aPassingScenarioPasses() throws {
        let scenario = try Self.scenario("Feature: F\n  Scenario: S\n    Given a\n")
        #expect(Self.verdict([.passed], for: scenario) == .passed)
    }

    @Test
    func aFailingStepIsReportedAtItsLine() throws {
        let scenario = try Self.scenario("Feature: F\n  Scenario: S\n    Given a\n    Then b\n")
        let verdict = Self.verdict([.passed, .failed("No.")], for: scenario)
        #expect(verdict == .failed(message: "v.feature:2 S\nStep: Then b (line 4)\nNo.", line: 4))
    }

    /// With where to add it, and a definition to start from.
    @Test
    func anUndefinedStepSaysWhereToAddItsDefinition() throws {
        let scenario = try Self.scenario("Feature: F\n  Scenario: S\n    Given 3 apples\n")
        let verdict = Self.verdict([.undefined], for: scenario)
        let expected = """
            v.feature:2 S
            Step: Given 3 apples (line 3)
            No step definition matches it. Add one to Specs/MySteps.swift:
            try registry.define("{int} apples") { world, context in
                throw StepFailure("Not written yet.")
            }
            """
        #expect(verdict == .failed(message: expected, line: 3))
    }

    @Test
    func anAmbiguousStepListsTheDefinitionsItMatches() throws {
        let scenario = try Self.scenario("Feature: F\n  Scenario: S\n    Given a\n")
        let verdict = Self.verdict([.ambiguous(["Steps.swift:1", "Steps.swift:4"])], for: scenario)
        let expected = "v.feature:2 S\nStep: Given a (line 3)\nMore than one step definition matches it:\n"
            + "  Steps.swift:1\n  Steps.swift:4"
        #expect(verdict == .failed(message: expected, line: 3))
    }

    /// Read as passing, it would check nothing: its keywords were most likely mistyped.
    @Test
    func aScenarioWithNoStepsFailsAtItsLine() throws {
        let scenario = try Self.scenario("Feature: F\n  Background:\n    Given bg\n  Scenario: S\n")
        guard case let .failed(message, line) = Self.verdict([], for: scenario) else {
            Issue.record("Expected a failure.")
            return
        }
        #expect(line == 4)
        #expect(message.contains("This scenario has no steps, so it checks nothing."))
    }

    @Test
    func aWorkInProgressThatFailsIsAnExpectedFailure() throws {
        let scenario = try Self.scenario("Feature: F\n  @wip\n  Scenario: S\n    Given a\n")
        let verdict = Self.verdict([.undefined], for: scenario)
        guard case let .expectedFailure(_, line) = verdict else {
            Issue.record("Expected an expected failure: \(verdict)")
            return
        }
        #expect(line == 4)
    }

    /// At the scenario's line in its feature, saying what to do, rather than in the test's own file.
    @Test
    func aWorkInProgressThatPassesFailsAtItsLineSayingToTakeTheTagOff() throws {
        let scenario = try Self.scenario("Feature: F\n  @wip\n  Scenario: S\n    Given a\n")
        #expect(
            Self.verdict([.passed], for: scenario)
                == .failed(message: "v.feature:3 S\nIt passes now: take @wip off.", line: 3)
        )
    }
}
