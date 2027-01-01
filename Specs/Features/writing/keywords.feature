Feature: Which words a feature file may use

  A feature file is made of keywords, such as `Scenario:` and `Given`, and your own words after them. SwiftGherkin
  reads the English keywords of Gherkin, with their other spellings.

  Background:
    Given the step definitions:
      | phrase                   | what it does                        |
      | a basket of {int} apples | puts that many apples in the basket |
      | {int} are eaten          | takes that many out                 |
      | {int} are left           | checks that so many are there       |

  Rule: A keyword's other spellings mean the same

    # The count column is there only so that `<count>` stays as it is in the file, which has an outline of its own.
    Scenario Outline: `<feature>:`, `<scenario>:`, `<outline>:` and `<examples>:` make a file that runs
      Given the file "words.feature":
        """
        <feature>: Apples
          <scenario>: One
            Given a basket of 1 apples

          <outline>: Some
            Given a basket of <count> apples

            <examples>:
              | count |
              | 2     |
        """
      When the tests run
      Then the test cases are:
        | test case                 | result |
        | words.feature:2 One       | passed |
        | words.feature:10 Some (2) | passed |
      And the tests report no problem

      Examples:
        | feature       | scenario | outline           | examples  | count   |
        | Feature       | Scenario | Scenario Outline  | Examples  | <count> |
        | Business Need | Example  | Scenario Template | Scenarios | <count> |
        | Ability       | Example  | Scenario Outline  | Scenarios | <count> |

    Scenario: A step may start with Given, When, Then, And, But or a star
      Given the file "steps.feature":
        """
        Feature: Apples
          Scenario: Every kind of step
            Given a basket of 1 apples
            And a basket of 4 apples
            When 1 are eaten
            * 1 are eaten
            Then 3 are left
            But 3 are left
        """
      When the tests run
      Then the steps went:
        | step                 | result |
        | a basket of 1 apples | passed |
        | a basket of 4 apples | passed |
        | 1 are eaten          | passed |
        | 1 are eaten          | passed |
        | 3 are left           | passed |
        | 3 are left           | passed |

  Rule: A file that says it is in another language is refused

    Scenario: A file in French is refused at the line that says so
      Given the file "pommes.feature":
        """
        # language: fr
        Fonctionnalité: Des pommes
        """
      And the file "apples.feature":
        """
        # language: en
        Feature: Apples
          Scenario: One
            Given a basket of 1 apples
        """
      When the tests run
      Then the test cases are:
        | test case            | result |
        | apples.feature:3 One | passed |
      And the tests report a problem at:
        | file           | line | the message mentions           |
        | pommes.feature | 1    | Only English keywords are read |
