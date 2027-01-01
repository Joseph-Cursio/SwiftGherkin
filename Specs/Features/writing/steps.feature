Feature: How a step finds its definition, and what the definition is given

  A step definition has a phrase, such as `{int} are eaten`, and Swift code to run. The part in braces is a
  parameter: it stands for a value in the step, and the code is given that value. A step with no definition, or with
  two, is in `results/missing_steps.feature`.

  Rule: A phrase matches the whole text of a step, whatever the step's keyword is

    Scenario: The same phrase serves a Given and a Then, but not a step with more words after it
      Given the step definitions:
        | phrase                   | what it does                        |
        | a basket of {int} apples | puts that many apples in the basket |
        | {int} are left           | checks that so many are there       |
      And the file "phrases.feature":
        """
        Feature: Phrases
          Scenario: Any keyword
            Given 0 are left
            When a basket of 2 apples
            Then 2 are left
            And 2 are left over
        """
      When the tests run
      Then the steps went:
        | step                 | result            |
        | 0 are left           | passed            |
        | a basket of 2 apples | passed            |
        | 2 are left           | passed            |
        | 2 are left over      | has no definition |

    # In Cucumber, `apple(s)` stands for "apple" and "apples", and `is/are` for "is" and "are". Here they stand for
    # themselves, as the README says.
    Scenario: A bracket or a slash in a phrase stands for itself
      Given the step definitions:
        | phrase         | what it does           |
        | {int} apple(s) | keeps what it is given |
        | it is/are ripe | keeps what it is given |
      And the file "phrases.feature":
        """
        Feature: Phrases
          Scenario: As written
            Given 2 apple(s)
            Then it is/are ripe
          Scenario: Read as Cucumber would
            Given 2 apples
        """
      When the tests run
      Then the steps went:
        | step           | result            |
        | 2 apple(s)     | passed            |
        | it is/are ripe | passed            |
        | 2 apples       | has no definition |

  Rule: A parameter gives the code a whole number, a number, a word, or the text between quotes

    Scenario: Each kind of parameter gives its value, and the quotes around text are left out
      Given the step definitions:
        | phrase                        | what it does           |
        | {int} apples weigh {float} kg | keeps what it is given |
        | the {word} ones say {string}  | keeps what it is given |
      And the file "values.feature":
        """
        Feature: Values
          Scenario: One of each
            Given 3 apples weigh 0.5 kg
            Then the dark-red ones say "eat me first"
            And the green ones say 'not yet'
        """
      When the tests run
      Then the steps were given:
        | parameter | value        |
        | {int}     | 3            |
        | {float}   | 0.5          |
        | {word}    | dark-red     |
        | {string}  | eat me first |
        | {word}    | green        |
        | {string}  | not yet      |

    Scenario: A number with a fraction isn't a whole number, and two words aren't one
      Given the step definitions:
        | phrase          | what it does           |
        | {int} apples    | keeps what it is given |
        | the {word} ones | keeps what it is given |
      And the file "values.feature":
        """
        Feature: Values
          Scenario: A fraction
            Given 1.5 apples
          Scenario: Two words
            Given the dark red ones
        """
      When the tests run
      Then the steps went:
        | step              | result            |
        | 1.5 apples        | has no definition |
        | the dark red ones | has no definition |

  Rule: The table or text under a step is given to its code

    Scenario: Text keeps its lines, and the spaces in front of them that go past its opening quotes
      Given the step definitions:
        | phrase        | what it does           |
        | the label is: | keeps what it is given |
      And the file "label.feature":
        """
        Feature: Labels
          Scenario: A label of two lines
            Given the label is:
              ```
              Apples
                from the garden
              ```
        """
      When the tests run
      Then the step was given the lines:
        | "Apples"            |
        | "  from the garden" |

    Scenario: A table keeps its rows, and `\|` in a cell stands for a bar
      Given the step definitions:
        | phrase      | what it does           |
        | the prices: | keeps what it is given |
      And the file "prices.feature":
        """
        Feature: Prices
          Scenario: Two prices
            Given the prices:
              | fruit      | price |
              | apple\|red | 2     |
        """
      When the tests run
      Then the step was given a table with the rows:
        """
        fruit, price
        apple|red, 2
        """

    Scenario: A step whose code needs a table fails without one
      Given the step definitions:
        | phrase       | what it does                              |
        | a basket of: | puts the fruit in its table in the basket |
      And the file "basket.feature":
        """
        Feature: Baskets
          Scenario: No table
            Given a basket of:
        """
      When the tests run
      Then the tests report a problem at:
        | file           | line | the message mentions                   |
        | basket.feature | 3    | "a basket of:" needs a table after it. |

    # A reader takes the table for something that is checked, and here nothing looks at it: the basket holds no plum.
    # Should a step fail when its code never asks for the table or text under it?
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/12
    @undecided
    Scenario: A step passes when it has a table that its code never looks at
      Given the step definitions:
        | phrase                   | what it does                        |
        | a basket of {int} apples | puts that many apples in the basket |
        | {int} are left           | checks that so many are there       |
      And the file "basket.feature":
        """
        Feature: Baskets
          Scenario: A table that nothing reads
            Given a basket of 1 apples
            Then 1 are left
              | plum |
        """
      When the tests run
      Then the tests report no problem
