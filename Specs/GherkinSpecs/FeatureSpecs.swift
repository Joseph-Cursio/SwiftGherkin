import Gherkin
import GherkinTesting
import Testing

/// Runs Specs/Features, as the README tells a project to.
struct FeatureSpecs {
    /// A file that doesn't parse would otherwise run none of its scenarios, and read as passing.
    @Test
    func everyFeatureFileParses() {
        FeatureFiles.shared.recordErrors()
    }

    @Test(arguments: FeatureFiles.shared.scenarios)
    func scenario(_ scenario: FeatureScenario) async throws {
        let runner = ScenarioRunner(registry: try GherkinSteps.registry()) { SpecWorld() }
        scenario.record(await runner.run(scenario.pickle), addStepsTo: "Specs/GherkinSpecs/GherkinSteps.swift")
    }
}
