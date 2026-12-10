import Gherkin

/// One scenario of a feature file, as an argument of the parameterized test that runs them all.
public struct FeatureScenario: Sendable, Identifiable {
    public let pickle: Pickle
    /// Its file's absolute path.
    public let filePath: String
    /// The module an issue recorded in its file is shown under: the test target's.
    public let module: String

    public init(pickle: Pickle, filePath: String, module: String) {
        self.pickle = pickle
        self.filePath = filePath
        self.module = module
    }

    public var id: String {
        pickle.id
    }

    public var fileName: String {
        String(filePath.split(separator: "/").last ?? Substring(filePath))
    }

    /// Its file, line and name, such as `relational_boundary.feature:30 < becomes <=`. An outline's line is its example
    /// row's, and an outline whose name has no placeholder gets the row's values after it, so that each row's test
    /// case has a name of its own.
    public var testDescription: String {
        var description = "\(fileName):\(pickle.exampleLine ?? pickle.line) \(pickle.name)"
        let values = pickle.exampleValues.map(\.value)
        if !values.isEmpty, !values.contains(where: { pickle.name.contains($0) }) {
            description += " (" + values.joined(separator: ", ") + ")"
        }
        if pickle.tags.contains("@undecided") {
            description += " [@undecided]"
        }
        return description
    }

    /// Whether it is tagged `@wip`, expected not to pass yet.
    public var isWorkInProgress: Bool {
        pickle.tags.contains("@wip")
    }
}
