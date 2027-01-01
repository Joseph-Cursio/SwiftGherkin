Feature: What you are told when a scenario fails

  A failure is shown at the line of the `.feature` file that was wrong, with the reason the step gave. The steps
  here are about a basket of fruit.

  Background:
    Given the step definitions:
      | phrase                   | what it does                                        |
      | a basket of {int} apples | puts that many apples in the basket                 |
      | a basket of:             | puts the fruit in its table in the basket           |
      | {int} are eaten          | takes that many out                                 |
      | {int} are left           | checks that so many are there                       |
      | the basket holds:        | checks that the basket holds the fruit in its table |
      | the handle is pulled     | throws an error of its own                          |

  Rule: A failure is shown at the step that failed, and says what was expected and what was there

    Scenario: A wrong number is reported at its step's line, with both numbers
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario: Two apples are eaten
            Given a basket of 5 apples
            When 2 are eaten
            Then 4 are left
        """
      When the tests run
      Then the tests report a problem at:
        | file           | line | the message mentions |
        | eating.feature | 5    | Two apples are eaten |
      And the one problem's message is:
        """
        eating.feature:2 Two apples are eaten
        Step: Then 4 are left (line 5)
        The fruit in the basket: not what the feature says.
          expected: 4
          actual:   3
        """

    Scenario: Two lists that differ are shown row by row
      Given the file "fruit.feature":
        """
        Feature: Fruit
          Scenario: The wrong fruit
            Given a basket of:
              | apple |
              | pear  |
            Then the basket holds:
              | apple |
              | plum  |
        """
      When the tests run
      Then the one problem's message is:
        """
        fruit.feature:2 The wrong fruit
        Step: Then the basket holds: (line 6)
        The basket: the rows differ. - is the feature's row, + the actual one.
            | apple |
          - | plum  |
          + | pear  |
        """

    Scenario: An error thrown by the code that a step calls fails the step, and is named
      Given the file "handle.feature":
        """
        Feature: Handles
          Scenario: It breaks
            When the handle is pulled
        """
      When the tests run
      Then the tests report a problem at:
        | file           | line | the message mentions |
        | handle.feature | 3    | handleBroke          |

  Rule: A scenario stops at its first failure, and the other scenarios still run

    Scenario: The steps after a failure don't run, and the next scenario does
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario: Wrong in the middle
            Given a basket of 5 apples
            Then 4 are left
            When 1 are eaten

          Scenario: Right
            Given a basket of 2 apples
            Then 2 are left
        """
      When the tests run
      Then the steps went:
        | step                 | result     |
        | a basket of 5 apples | passed     |
        | 4 are left           | failed     |
        | 1 are eaten          | didn't run |
        | a basket of 2 apples | passed     |
        | 2 are left           | passed     |

    Scenario: Every scenario that fails is reported, not only the first
      Given the file "eating.feature":
        """
        Feature: Eating
          Scenario: One wrong
            Then 1 are left

          Scenario: Another wrong
            Then 2 are left
        """
      When the tests run
      Then the tests report a problem at:
        | file           | line | the message mentions |
        | eating.feature | 3    | One wrong            |
        | eating.feature | 6    | Another wrong        |
