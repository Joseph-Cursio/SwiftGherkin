# SwiftGherkin

Gherkin feature files run as Swift Testing tests, with no dependencies. Write what a tool does as scenarios in `.feature` files, define the steps in Swift, and every scenario becomes a test case of its own, so the documentation can't quietly become wrong.

It began as the runner for [SwiftMutator](https://github.com/Joseph-Cursio/SwiftMutator)'s specs, and is shared so other packages can have living documentation too.

## What's in it

- **`Gherkin`**: the parser, the pickle compiler (a runnable scenario for each scenario and each example row), step matching and the scenario runner. Foundation only.
- **`GherkinTesting`**: a folder of `.feature` files as a Swift Testing parameterized test. It finds and parses the files, names each test case by file, line and scenario, and records a failure at the failing step's line in the `.feature` file, so Xcode opens the feature there. It imports the toolchain's Testing, not the swift-testing package.

## Using it

Add it to the package whose behaviour the features describe, for a test target only, so that packages depending on yours never fetch it:

```swift
dependencies: [
    .package(url: "https://github.com/Joseph-Cursio/SwiftGherkin.git", from: "0.1.0"),
],
targets: [
    .testTarget(
        name: "MySpecs",
        dependencies: [
            "MyLibrary",
            .product(name: "Gherkin", package: "SwiftGherkin"),
            .product(name: "GherkinTesting", package: "SwiftGherkin"),
        ],
        path: "Specs/MySpecs"
    ),
]
```

Keep the features beside it, say in `Specs/Features`, and write three things in the target.

**A world**, the state one scenario builds up. Each scenario gets a new one, so scenarios run in parallel:

```swift
final class World {
    var input: String?
    var output: [String]?
}
```

**The step definitions.** A phrase matches a step's whole text, whatever its keyword. A step fails by throwing; `StepFailure`, `expect`, `expectEqual` and `expectEqual(rows:)` throw with a message that says what differs:

```swift
import Gherkin

enum MySteps {
    static func registry() throws -> StepRegistry<World> {
        var registry = StepRegistry<World>()
        try registry.define("the input:") { world, context in
            world.input = try context.docString().content
        }
        try registry.define("it is split into {int} words") { world, context in
            guard case let .int(count) = context.arguments[0] else {
                throw StepFailure("{int} gives an int.")
            }
            let words = (world.input ?? "").split(separator: " ")
            try expectEqual(words.count, count, what: "The number of words")
        }
        return registry
    }
}
```

**The tests that run the features:**

```swift
import Foundation
import Gherkin
import GherkinTesting
import Testing

extension FeatureFiles {
    /// Specs/Features, found from this file's path, so it is the checkout's wherever the package is built.
    static let shared = FeatureFiles(
        directory: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Features")
    )
}

struct FeatureSpecs {
    /// A file that doesn't parse would otherwise run none of its scenarios, and read as passing.
    @Test
    func everyFeatureFileParses() {
        FeatureFiles.shared.recordErrors()
    }

    @Test(arguments: FeatureFiles.shared.scenarios)
    func scenario(_ scenario: FeatureScenario) async throws {
        let runner = ScenarioRunner(registry: try MySteps.registry()) { World() }
        scenario.record(await runner.run(scenario.pickle), addStepsTo: "Specs/MySpecs/MySteps.swift")
    }
}
```

A step that no definition matches fails with a definition to start from. Two tags change how a scenario runs:

- `@wip`: not expected to pass yet. Its failure is recorded as a known issue, and once it passes the test fails at the scenario's line, saying to take the tag off.
- `@undecided`: it states what happens today, which may not be what should happen. It runs like any other, and its test case's name ends in `[@undecided]`.

## Writing features

[Writing features](Docs/features-guide.md) covers what deserves a scenario, how to word it, where its expected result should come from, and how to make sure it can fail. It also says which parts are standard Gherkin and which are conventions of these projects.

## Saying what the features are for

Features are usually filed by how the code is arranged. [Writing an outcomes page](Docs/outcomes-guide.md) shows how to group them by what they let a user do, and how to say what is missing. It has a template, and a test that fails when the page leaves out a feature.

## How much of Gherkin it reads

Features need little of Gherkin, so it reads English keywords only: `Feature` (or `Business Need` or `Ability`), `Rule`, `Background`, `Scenario` (or `Example`), `Scenario Outline` (or `Scenario Template`) with `Examples` (or `Scenarios`), the steps `Given`, `When`, `Then`, `And`, `But` and `*`, tags, comments, doc strings and tables.

A step phrase is literal text with four parameters: `{int}`, `{float}`, `{word}` (anything up to whitespace) and `{string}` (in double or single quotes, which the value leaves out). That is a subset of Cucumber Expressions: `(s)` and `/` are literal, not optional text or alternatives, and `\{` stands for a brace. A step that two phrases match fails as ambiguous.

It is stricter than Cucumber wherever a slip would let a scenario pass having checked nothing:

- a scenario with no steps fails;
- an outline needs at least one example row;
- a line under a Scenario, Background or Examples that looks like a step or keyword written wrongly (`then` in lower case, `Then:` with a colon, `Thne`, `Scenario` without its colon) is a parse error, not description. Given, When and Then are recognised with one letter missing, added or wrong, or two neighbouring letters swapped, unless that makes another word that a description may start with, such as `The`.

## Its own features

SwiftGherkin describes itself in the same way. [Specs](Specs/README.md) has its features, the steps they use and the tests that run them, which you can read as an example. [Desired outcomes](Specs/OUTCOMES.md) says what you should be able to do with it, and what is missing.

## Development

```
swift test
```

That runs the unit tests in `Tests` and the features in `Specs`.

It needs Swift 6.1 or later. CI runs the tests on macOS and Linux, with Swift 6.1 and a newer Swift, and SwiftLint with the shared rules in [SwiftLintConfig](https://github.com/Joseph-Cursio/SwiftLintConfig), which `.swiftlint.yml` expects checked out beside this repo.

## License

MIT. See [LICENSE](LICENSE).
