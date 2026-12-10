#if canImport(Testing)
import Gherkin
import Testing

extension FeatureScenario: CustomTestStringConvertible {
    /// `line` of its feature file, where Xcode shows an issue recorded there.
    public func sourceLocation(line: Int) -> SourceLocation {
        SourceLocation(fileID: "\(module)/\(fileName)", filePath: filePath, line: max(line, 1), column: 1)
    }

    /// Records an issue at the line of its feature file that `result`, its run, failed at, if it failed. A `@wip`
    /// scenario's failure is recorded as a known issue, and its passing as a failure, so that the tag comes off.
    /// `addStepsTo` is where a step that no definition matches should be added, such as `Specs/MySteps.swift`.
    public func record(_ result: ScenarioResult, addStepsTo: String) {
        switch ScenarioVerdict(of: result, for: self, addStepsTo: addStepsTo) {
        case .passed:
            break

        case let .failed(message, line):
            Issue.record("\(message)", sourceLocation: sourceLocation(line: line))

        case let .expectedFailure(message, line):
            let location = sourceLocation(line: line)
            withKnownIssue("Tagged @wip: not expected to pass yet.", sourceLocation: location) {
                Issue.record("\(message)", sourceLocation: location)
            }
        }
    }
}
#endif
