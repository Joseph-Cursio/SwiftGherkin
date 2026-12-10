import Gherkin
import GherkinTesting
import Testing

/// How a scenario's test case is named, and which tags change how it is run.
struct FeatureScenarioTests {
    private static func scenarios(_ source: String) throws -> [FeatureScenario] {
        try PickleCompiler.compile(GherkinParser.parse(source, uri: "v.feature")).map {
            FeatureScenario(pickle: $0, filePath: "/specs/v.feature", module: "MySpecs")
        }
    }

    @Test
    func aScenarioIsNamedByItsFileLineAndName() throws {
        let scenarios = try Self.scenarios("Feature: F\n  Scenario: S\n    Given a\n")
        #expect(scenarios.map(\.testDescription) == ["v.feature:2 S"])
        #expect(scenarios.map(\.id) == ["v.feature:2"])
    }

    /// Otherwise every row's test case would have the same name.
    @Test
    func anOutlineWhoseNameHasNoPlaceholderGetsItsRowsValues() throws {
        let source = """
            Feature: F
              Scenario Outline: S
                Given <a> and <b>

                Examples:
                  | a | b |
                  | 1 | x |
            """
        #expect(try Self.scenarios(source).map(\.testDescription) == ["v.feature:7 S (1, x)"])
    }

    @Test
    func anUndecidedScenarioSaysSoInItsName() throws {
        let scenarios = try Self.scenarios("Feature: F\n  @undecided\n  Scenario: S\n    Given a\n")
        #expect(scenarios.map(\.testDescription) == ["v.feature:3 S [@undecided]"])
    }

    @Test
    func onlyAWipTagMakesAScenarioWorkInProgress() throws {
        let scenarios = try Self.scenarios(
            "Feature: F\n  @wip\n  Scenario: W\n    Given a\n  @wipe\n  Scenario: N\n    Given a\n"
        )
        #expect(scenarios.map(\.isWorkInProgress) == [true, false])
    }

    @Test
    func aWipTagOnTheFeatureCoversItsScenarios() throws {
        let scenarios = try Self.scenarios("@wip\nFeature: F\n  Scenario: S\n    Given a\n")
        #expect(scenarios.map(\.isWorkInProgress) == [true])
    }

    @Test
    func anIssueIsShownUnderTheTestTargetAtTheFeaturesLine() throws {
        let scenario = try #require(try Self.scenarios("Feature: F\n  Scenario: S\n    Given a\n").first)
        let location = scenario.sourceLocation(line: 3)
        #expect(location.fileID == "MySpecs/v.feature")
        #expect(location.line == 3)
    }
}
