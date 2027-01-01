Feature: Feature files run as tests

  You keep a folder of `.feature` files and define their steps in Swift. Swift Testing then runs each scenario as a
  test case of its own. Here the folder belongs to a small project whose steps are about a basket of fruit, and a table
  says what each step definition does. What happens when a scenario fails is in `results/failures.feature`.

  Background:
    Given the step definitions:
      | phrase                   | what it does                        |
      | a basket of {int} apples | puts that many apples in the basket |
      | {int} are eaten          | takes that many out                 |
      | {int} are left           | checks that so many are there       |

  Rule: Every scenario in the folder is a test case, named by its file, line and name

    Scenario: Two scenarios in one file are two test cases, and each has its own result
      Given the file "eating.feature":
        """
        Feature: Eating

          Scenario: One apple is eaten
            Given a basket of 5 apples
            When 1 are eaten
            Then 4 are left

          Scenario: Two apples are eaten
            Given a basket of 5 apples
            When 2 are eaten
            Then 4 are left
        """
      When the tests run
      Then the test cases are:
        | test case                             | result |
        | eating.feature:3 One apple is eaten   | passed |
        | eating.feature:8 Two apples are eaten | failed |

    Scenario: Files in folders inside the folder run too, and hidden files and other kinds of file don't
      Given the file "b.feature":
        """
        Feature: B
          Scenario: At the top
            Given a basket of 1 apples
        """
      And the file "fruit/red/a.feature":
        """
        Feature: A
          Scenario: Two folders down
            Given a basket of 1 apples
        """
      And the file ".draft.feature":
        """
        Feature: Hidden
          Scenario: Hidden
            Given a basket of 1 apples
        """
      And the file "notes.txt":
        """
        Feature: Notes
          Scenario: Not in a feature file
            Given a basket of 1 apples
        """
      When the tests run
      Then the test cases are:
        | test case                    | result |
        | b.feature:2 At the top       | passed |
        | a.feature:2 Two folders down | passed |
      And the tests report no problem

  Rule: Each scenario starts with nothing from the one before

    Scenario: Apples put in the basket by one scenario aren't there in the next
      Given the file "fresh.feature":
        """
        Feature: Fresh baskets
          Scenario: Five apples
            Given a basket of 5 apples
            Then 5 are left
          Scenario: No apples yet
            Then 0 are left
        """
      When the tests run
      Then the test cases are:
        | test case                     | result |
        | fresh.feature:2 Five apples   | passed |
        | fresh.feature:5 No apples yet | passed |

  Rule: A background's steps run before the steps of every scenario, the feature's first and then the rule's

    Scenario: A scenario in a rule gets both backgrounds, and one outside it gets only the feature's
      Given the file "background.feature":
        """
        Feature: Backgrounds
          Background:
            Given a basket of 5 apples

          Scenario: Outside the rule
            Then 5 are left

          Rule: Somebody is hungry
            Background:
              Given 2 are eaten

            Scenario: Inside the rule
              Then 3 are left
        """
      When the tests run
      Then the steps went:
        | step                 | result |
        | a basket of 5 apples | passed |
        | 5 are left           | passed |
        | a basket of 5 apples | passed |
        | 2 are eaten          | passed |
        | 3 are left           | passed |
