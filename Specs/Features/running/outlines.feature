Feature: An outline runs once for each row of its examples

  A `Scenario Outline` is one scenario to be tried with several values. Its `Examples:` table has a column for each
  value, and `<name>` in a step stands for the value in the column called `name`.

  Background:
    Given the step definitions:
      | phrase                   | what it does                                        |
      | a basket of {int} apples | puts that many apples in the basket                 |
      | a basket of:             | puts the fruit in its table in the basket           |
      | {int} are eaten          | takes that many out                                 |
      | {int} are left           | checks that so many are there                       |
      | the basket holds:        | checks that the basket holds the fruit in its table |
      | the label says {string}  | keeps what it is given                              |
      | the label is:            | keeps what it is given                              |

  Rule: Each row is a test case of its own, so one wrong row doesn't hide the others

    Scenario: Three rows are three test cases, each at its row's line, and only the wrong row fails
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario Outline: After eating <eaten> of 5, <left> are left
            Given a basket of 5 apples
            When <eaten> are eaten
            Then <left> are left

            Examples:
              | eaten | left |
              | 1     | 4    |
              | 2     | 2    |
              | 5     | 0    |
        """
      When the tests run
      Then the test cases are:
        | test case                                         | result |
        | eating.feature:9 After eating 1 of 5, 4 are left  | passed |
        | eating.feature:10 After eating 2 of 5, 2 are left | failed |
        | eating.feature:11 After eating 5 of 5, 0 are left | passed |

    Scenario: When the outline's name has no column in it, the row's values are put after the name
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario Outline: Eating some
            Given a basket of 5 apples
            When <eaten> are eaten
            Then <left> are left

            Examples:
              | eaten | left |
              | 1     | 4    |
              | 2     | 3    |
        """
      When the tests run
      Then the test cases are:
        | test case                            | result |
        | eating.feature:9 Eating some (1, 4)  | passed |
        | eating.feature:10 Eating some (2, 3) | passed |

    Scenario: The rows of every examples table run
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario Outline: <left> left
            Given a basket of 5 apples
            When <eaten> are eaten
            Then <left> are left

            Examples: Some are eaten
              | eaten | left |
              | 1     | 4    |

            Examples: All are eaten
              | eaten | left |
              | 5     | 0    |
        """
      When the tests run
      Then the test cases are:
        | test case                | result |
        | eating.feature:9 4 left  | passed |
        | eating.feature:13 0 left | passed |

  Rule: A column's name in angle brackets stands for its value, in a step and in the table or text under it

    Scenario: A value is filled in inside a table and inside text
      Given the file "fruit.feature":
        """
        Feature: Fruit
          Scenario Outline: A <fruit>
            Given a basket of:
              | <fruit> |
            Then the basket holds:
              | pear |
            And the label is:
              ```
              One <fruit>, ripe
              ```

            Examples:
              | fruit |
              | pear  |
        """
      When the tests run
      Then the tests report no problem
      And the step was given the lines:
        | "One pear, ripe" |

    # No column is called `friut`, so the step gets the text as it is written. A step that only looks at whether there
    # is some text would pass without ever seeing a pear. Should an outline be refused when a name in angle brackets has
    # no column, or when a column is never used?
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/10
    @undecided
    Scenario: A misspelt column name isn't noticed, and the step gets the name instead of the value
      Given the file "fruit.feature":
        """
        Feature: Fruit
          Scenario Outline: A label
            Then the label says "<friut>"

            Examples:
              | fruit |
              | pear  |
        """
      When the tests run
      Then the tests report no problem
      And the steps were given:
        | parameter | value   |
        | {string}  | <friut> |
