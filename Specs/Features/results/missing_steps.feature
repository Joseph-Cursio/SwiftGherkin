Feature: What you are told when a step has no definition, or two

  You can write a scenario before the Swift code of its steps. The tests then fail, and the message holds a definition
  to paste and fill in.

  Rule: A step that no definition matches fails, and its message has a definition to start from

    Scenario: The message says where the definition goes, and gives it ready to paste
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario: Some are eaten
            When 2 "red" apples are eaten
        """
      When the tests run
      Then the tests report a problem at:
        | file           | line | the message mentions           |
        | eating.feature | 3    | No step definition matches it. |
      And the one problem's message is:
        """
        eating.feature:2 Some are eaten
        Step: When 2 "red" apples are eaten (line 3)
        No step definition matches it. Add one to MySteps.swift:
        try registry.define("{int} {string} apples are eaten") { world, context in
            throw StepFailure("Not written yet.")
        }
        """

    Scenario: A step with a table is given a definition that says how to read it
      Given the file "fruit.feature":
        """
        Feature: Fruit
          Scenario: A basket
            Given a basket of:
              | apple |
        """
      When the tests run
      Then the one problem's message is:
        """
        fruit.feature:2 A basket
        Step: Given a basket of: (line 3)
        No step definition matches it. Add one to MySteps.swift:
        try registry.define("a basket of:") { world, context in
            throw StepFailure("Not written yet. Its table is context.dataTable().")
        }
        """

    Scenario: A step with text under it is given a definition that says how to read it
      Given the file "label.feature":
        """
        Feature: Labels
          Scenario: A label
            Given the label is:
              ```
              Ripe pears
              ```
        """
      When the tests run
      Then the one problem's message is:
        """
        label.feature:2 A label
        Step: Given the label is: (line 3)
        No step definition matches it. Add one to MySteps.swift:
        try registry.define("the label is:") { world, context in
            throw StepFailure("Not written yet. Its doc string is context.docString().")
        }
        """

  Rule: In the suggested phrase, numbers and quoted text are parameters

    Scenario: A whole number, a number with a fraction and quoted text each become a parameter
      Given the file "phrases.feature":
        """
        Feature: Phrases
          Scenario: A whole number
            Given -3 apples
          Scenario: A fraction
            Given 1.5 kg of apples
          Scenario: Quotes
            Given the 'red' and "green" ones
          Scenario: A digit in a name
            Given the sort called B52
        """
      When the tests run
      Then the phrases to start from are:
        | step                       | phrase                         |
        | -3 apples                  | {int} apples                   |
        | 1.5 kg of apples           | {float} kg of apples           |
        | the 'red' and "green" ones | the {string} and {string} ones |
        | the sort called B52        | the sort called B52            |

    # Everything between two apostrophes is taken for quoted text. Today the phrase is `the basket{string}t shut`.
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/9
    @wip
    Scenario: Apostrophes inside words aren't quotes
      Given the file "phrases.feature":
        """
        Feature: Phrases
          Scenario: Two apostrophes
            Given the basket's lid isn't shut
        """
      When the tests run
      Then the phrases to start from are:
        | step                        | phrase                      |
        | the basket's lid isn't shut | the basket's lid isn't shut |

  Rule: A step that two definitions match fails, and its message names both and where they are

    Scenario: Two phrases that both match a step are listed
      Given the step definitions:
        | phrase         | what it does                  |
        | {int} are left | checks that so many are there |
        | 0 are {word}   | keeps what it is given        |
      And the file "eating.feature":
        """
        Feature: Eating
          Scenario: None left
            Then 0 are left
          Scenario: One phrase matches
            Then 0 are eaten
        """
      When the tests run
      Then the steps went:
        | step        | result              |
        | 0 are left  | has two definitions |
        | 0 are eaten | passed              |
      And the one problem's message is:
        """
        eating.feature:2 None left
        Step: Then 0 are left (line 3)
        More than one step definition matches it:
          "{int} are left" at MySteps.swift:1
          "0 are {word}" at MySteps.swift:2
        """
