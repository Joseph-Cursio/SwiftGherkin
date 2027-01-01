/// Gherkin's English keywords, the only language the parser reads.
enum Keywords {
    static let feature = ["Feature", "Business Need", "Ability"]
    static let rule = ["Rule"]
    static let background = ["Background"]
    static let scenario = ["Scenario", "Example"]
    static let outline = ["Scenario Outline", "Scenario Template"]
    static let examples = ["Examples", "Scenarios"]
    /// Each with the space that must follow it, so `Givens` isn't read as a step.
    static let steps: [(keyword: String, type: StepKeyword)] = [
        ("Given ", .given), ("When ", .when), ("Then ", .then), ("And ", .and), ("But ", .but), ("* ", .star),
    ]

    /// Words that are one letter from Given, When or Then, and that a description may well start with. A rarer word,
    /// such as "thegn", is taken for a slip: its author is told, where a step left out would go unseen.
    private static let wordsNearSteps: Set<String> = [
        // Near Given.
        "give", "giver", "gives", "givens", "liven", "riven",
        // Near When.
        "hen", "ween", "wen", "whee", "whens", "whet", "whew", "whey", "wren",
        // Near Then.
        "teen", "ten", "than", "the", "thee", "them", "thens", "they", "thin",
        // Names of people and places.
        "chen", "niven", "shen", "thea", "theo", "tien", "wien", "zhen",
    ]

    /// Given, When or Then, if `word`, in lower case, is a slip of it: two neighbouring letters swapped, or one letter
    /// missing, added or wrong. And and But are left out: they are so short that words such as "any" and "buy" are as
    /// near, and a scenario seldom starts with them.
    static func stepKeyword(misspeltAs word: String) -> String? {
        guard word.allSatisfy(\.isLetter), !wordsNearSteps.contains(word) else {
            return nil
        }
        return ["Given", "When", "Then"].first { keyword in
            // What is left of each once the letters they start and end with alike are gone.
            let start = zip(word, keyword.lowercased()).prefix { $0 == $1 }.count
            let rests = (word.dropFirst(start), keyword.lowercased().dropFirst(start))
            let end = zip(rests.0.reversed(), rests.1.reversed()).prefix { $0 == $1 }.count
            let (typed, meant) = (rests.0.dropLast(end), rests.1.dropLast(end))
            return max(typed.count, meant.count) == 1 || (typed.count == 2 && typed.elementsEqual(meant.reversed()))
        }
    }
}
