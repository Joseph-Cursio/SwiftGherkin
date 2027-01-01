@testable import Gherkin
import Testing

/// A line under a scenario, background or examples that would be read as description, but looks like a step or a
/// keyword written wrongly. Read as description, it would leave a step out, and the scenario could pass having checked
/// nothing.
extension ParserErrorTests {
    static let mistypedKeywordCases: [Case] = [
        Case(
            testDescription: "a step in lower case, alone in its scenario",
            source: "Feature: F\n  Scenario: S\n    then there are no mutants\n",
            line: 3,
            message: "\"then there are no mutants\" would be read as the scenario's description, but it looks like a "
                + "step"
        ),
        Case(
            testDescription: "a Given in lower case before a When",
            source: "Feature: F\n  Scenario: S\n    given the code\n    When it runs\n",
            line: 3,
            message: "looks like a step"
        ),
        Case(
            testDescription: "a star with no space after it",
            source: "Feature: F\n  Scenario: S\n    *a\n",
            line: 3,
            message: "looks like a step"
        ),
        Case(
            testDescription: "a step in lower case in a background",
            source: "Feature: F\n  Background:\n    given x\n",
            line: 3,
            message: "the background's description, but it looks like a step"
        ),
        Case(
            testDescription: "a step in lower case under Examples",
            source: "Feature: F\n  Scenario Outline: S\n    Given <a>\n  Examples:\n    and more\n"
                + "    | a |\n    | 1 |\n",
            line: 5,
            message: "the examples' description"
        ),
        Case(
            testDescription: "a step with two letters of its keyword swapped",
            source: "Feature: F\n  Scenario: S\n    Thne 9 are left\n    Given a\n",
            line: 3,
            message: "\"Thne 9 are left\" would be read as the scenario's description, but it looks like a step. Did "
                + "you mean Then?"
        ),
        Case(
            testDescription: "a keyword with a letter missing, in a background",
            source: "Feature: F\n  Background:\n    Givn a\n    Given b\n",
            line: 3,
            message: "the background's description, but it looks like a step. Did you mean Given?"
        ),
        Case(
            testDescription: "a keyword with a letter doubled, under Examples",
            source: "Feature: F\n  Scenario Outline: S\n    Given <a>\n  Examples:\n    Thenn b\n"
                + "    | a |\n    | 1 |\n",
            line: 5,
            message: "the examples' description, but it looks like a step. Did you mean Then?"
        ),
        Case(
            testDescription: "a keyword with a letter added",
            source: "Feature: F\n  Scenario: S\n    Wheun a\n",
            line: 3,
            message: "Did you mean When?"
        ),
        Case(
            testDescription: "a keyword with a wrong letter, in lower case",
            source: "Feature: F\n  Scenario: S\n    giben a\n",
            line: 3,
            message: "Did you mean Given?"
        ),
        Case(
            testDescription: "a keyword with a colon",
            source: "Feature: F\n  Scenario: S\n    Then: 9 are left\n    Given a\n",
            line: 3,
            message: "Did you mean Then? A step starts with Given, When, Then, And, But or *, spelt and capitalised as "
                + "here and followed by a space, not a colon. Start a description with another word."
        ),
        Case(
            testDescription: "a keyword in lower case with a colon and no space",
            source: "Feature: F\n  Scenario: S\n    and:9 are left\n",
            line: 3,
            message: "Did you mean And?"
        ),
        Case(
            testDescription: "a misspelt keyword with a colon",
            source: "Feature: F\n  Scenario: S\n    Hwen: a\n",
            line: 3,
            message: "Did you mean When?"
        ),
        Case(
            testDescription: "a slip on a description's second line",
            source: "Feature: F\n  Scenario: S\n    Some words.\n    Thne 9 are left\n    Given a\n",
            line: 4,
            message: "Did you mean Then?"
        ),
        Case(
            testDescription: "a scenario without its colon, after another scenario",
            source: "Feature: F\n  Scenario: A\n  Scenario B\n    Given b\n",
            line: 3,
            message: "it looks like Scenario:"
        ),
        Case(
            testDescription: "a scenario keyword in lower case, after another scenario",
            source: "Feature: F\n  Scenario: A\n  scenario outline: B\n    Given <x>\n",
            line: 3,
            message: "it looks like Scenario Outline:"
        ),
        Case(
            testDescription: "the first scenario without its colon",
            source: "Feature: F\n  Scenario S\n    Given a\n",
            line: 2,
            message: "\"Scenario S\" looks like a keyword without its colon, so the step on line 3 is in no Scenario"
        ),
        Case(
            testDescription: "Example: where Examples: was meant",
            source: "Feature: F\n  Scenario Outline: S\n    Given <a>\n  Example:\n    | a |\n    | 1 |\n",
            line: 4,
            message: "Did you mean Examples:?"
        ),
    ]

    /// First words that aren't slips, though all but the last line's are one letter from Given, When or Then. Of those,
    /// "Thus" has two wrong letters side by side, which isn't a swap, "We" and "Women" have more than one letter
    /// missing or added, and the others are as near to And and But.
    static let wordsThatStartDescriptions = [
        "Give", "Giver", "Gives", "Givens", "Liven", "Riven",
        "Hen", "Ween", "Wen", "Whee", "Whens", "Whet", "Whew", "Whey", "Wren",
        "Teen", "Ten", "Than", "The", "Thee", "Them", "Thens", "They", "Thin",
        "Chen", "Niven", "Shen", "Thea", "Theo", "Tien", "Wien", "Zhen",
        "THE", "Then,", "The:",
        "Thus", "We", "Women", "Any", "Buy",
    ]

    @Test(arguments: wordsThatStartDescriptions)
    func aDescriptionMayStartWithAWordThatIsNearAKeyword(_ word: String) throws {
        let source = "Feature: F\n  Scenario: S\n    \(word) shop is closed.\n    Given a\n"
        let document = try GherkinParser.parse(source, uri: "good.feature")
        guard case let .scenario(scenario)? = document.feature?.children.first else {
            Issue.record("No scenario in \(document)")
            return
        }
        #expect(scenario.description == "\(word) shop is closed.")
        #expect(scenario.steps.map(\.text) == ["a"])
    }
}
