Feature: A slip in a feature file fails the tests instead of passing unseen

  In Gherkin, the lines between `Scenario:` and its first step are a description, which nothing runs. So a mistyped step
  there could be left out without a word, and its scenario pass with less checked than it says, or nothing. SwiftGherkin
  fails instead when the step's keyword is in the wrong case, misspelt or followed by a colon, or when a keyword such as
  `Scenario:` has lost its colon. A slip that makes another word can still be missed, such as `The` for `Then`.

  Background:
    Given the step definitions:
      | phrase                   | what it does                        |
      | a basket of {int} apples | puts that many apples in the basket |
      | {int} are left           | checks that so many are there       |

  Rule: A scenario with no steps fails

    Scenario: A scenario with no steps fails at its own line, even when a background has steps
      Given the file "empty.feature":
        """
        Feature: Empty
          Background:
            Given a basket of 5 apples

          Scenario: Nothing is said
        """
      When the tests run
      Then the tests report a problem at:
        | file          | line | the message mentions                              |
        | empty.feature | 5    | This scenario has no steps, so it checks nothing. |

  Rule: A line that looks like a mistyped step or keyword stops its file, and the message names the line

    Scenario: A step in lower case is refused
      Given the file "typo.feature":
        """
        Feature: Typos
          Scenario: Apples
            Given a basket of 5 apples

          Scenario: No capital
            then 9 are left
        """
      When the tests run
      Then there are no test cases
      And the tests report a problem at:
        | file               | line | the message mentions                              |
        | typo.feature       | 6    | "then 9 are left" would be read as the scenario's |
        | FeatureSpecs.swift | 1    | No scenarios found                                |

    Scenario: A step in lower case is refused under a background too
      Given the file "typo.feature":
        """
        Feature: Typos
          Background:
            given a basket of 9 apples

          Scenario: Apples
            Given a basket of 5 apples
        """
      When the tests run
      Then there are no test cases
      And the tests report a problem at:
        | file               | line | the message mentions                                           |
        | typo.feature       | 3    | "given a basket of 9 apples" would be read as the background's |
        | FeatureSpecs.swift | 1    | No scenarios found                                             |

    Scenario: A step in lower case is refused under Examples too
      Given the file "typo.feature":
        """
        Feature: Typos
          Scenario Outline: Apples
            Given a basket of <count> apples

            Examples:
              then 9 are left
              | count |
              | 5     |
        """
      When the tests run
      Then there are no test cases
      And the tests report a problem at:
        | file               | line | the message mentions                             |
        | typo.feature       | 6    | "then 9 are left" would be read as the examples' |
        | FeatureSpecs.swift | 1    | No scenarios found                               |

    Scenario Outline: A first step written as `<step>` is refused
      Given the file "typo.feature":
        """
        Feature: Typos
          Scenario: Apples
            <step>
            Given a basket of 5 apples
        """
      When the tests run
      Then there are no test cases
      And the tests report a problem at:
        | file               | line | the message mentions                       |
        | typo.feature       | 3    | looks like a step. Did you mean <keyword>? |
        | FeatureSpecs.swift | 1    | No scenarios found                         |

      Examples:
        | step                        | keyword |
        | Thne 9 are left             | Then    |
        | Then: 9 are left            | Then    |
        | Givn a basket of 9 apples   | Given   |
        | Givven a basket of 9 apples | Given   |

    Scenario: A scenario without its colon is refused
      Given the file "typo.feature":
        """
        Feature: Typos
          Scenario: Apples
            Given a basket of 5 apples

          Scenario No colon
            Then 9 are left
        """
      And the file "other.feature":
        """
        Feature: Other
          Scenario: Two
            Given a basket of 2 apples
        """
      When the tests run
      Then the tests report a problem at:
        | file         | line | the message mentions             |
        | typo.feature | 5    | Unknown line "Scenario No colon" |

    # `The` is one letter from `Then`, but a description may well start with it.
    Scenario: A scenario may still have a description, when it doesn't look like a step
      Given the file "described.feature":
        """
        Feature: Descriptions
          Scenario: Apples
            The shop is closed on Mondays.

            Given a basket of 5 apples
            Then 5 are left
        """
      When the tests run
      Then the test cases are:
        | test case                  | result |
        | described.feature:2 Apples | passed |
      And the tests report no problem

    # The words under `Feature:` and `Rule:` may say anything, as they are where a feature is explained. So a whole
    # scenario there that is written in lower case is read as part of the explanation. If one of its lines were right, the
    # file would be refused. Should a line there that looks like a keyword be refused too?
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/6
    @undecided
    Scenario: The first scenario is left out without a word when all of it is in lower case
      Given the file "lower.feature":
        """
        Feature: Lower case
          scenario: No capitals
            given a basket of 5 apples
            then 9 are left

          Scenario: Capitals
            Given a basket of 5 apples
            Then 5 are left
        """
      When the tests run
      Then the test cases are:
        | test case                | result |
        | lower.feature:6 Capitals | passed |
      And the tests report no problem

  Rule: An outline needs at least one row of examples

    Scenario Outline: An outline with <what> is refused
      Given the file "outline.feature":
        """
        Feature: Outlines
          Scenario Outline: Some apples
            Given a basket of <count> apples
        <examples>
        """
      And the file "other.feature":
        """
        Feature: Other
          Scenario: Two
            Given a basket of 2 apples
        """
      When the tests run
      Then the tests report a problem at:
        | file            | line   | the message mentions |
        | outline.feature | <line> | <message>            |

      Examples:
        | what                      | examples                   | line | message                   |
        | no examples               |                            | 2    | needs Examples            |
        | a column name but no rows | Examples:\n    \| count \| | 4    | have a header but no rows |

  Rule: A file that can't be read fails the tests, and the other files still run

    Scenario: A file with a mistake is reported, and the scenario in the file beside it runs
      Given the file "bad.feature":
        """
        Feature: Bad
          Scenario: Apples
            Given a basket of 5 apples
            They are red.
        """
      And the file "good.feature":
        """
        Feature: Good
          Scenario: Apples
            Given a basket of 5 apples
        """
      When the tests run
      Then the test cases are:
        | test case             | result |
        | good.feature:2 Apples | passed |
      And the tests report a problem at:
        | file        | line | the message mentions         |
        | bad.feature | 4    | Unknown line "They are red." |

    # The README gives two tests to copy: one that checks that every file parses, and one that runs the scenarios. Only
    # the first reports a file that can't be read. Should the second do so as well, so that nobody has to have both?
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/11
    @undecided
    Scenario: A project that leaves out the README's first test isn't told about a file with a mistake
      Given the file "bad.feature":
        """
        Feature: Bad
          Scenario: Apples
            Given a basket of 5 apples
            They are red.
        """
      And the file "good.feature":
        """
        Feature: Good
          Scenario: Apples
            Given a basket of 5 apples
        """
      When the tests run, without the README's test that every file parses
      Then the test cases are:
        | test case             | result |
        | good.feature:2 Apples | passed |
      And the tests report no problem

  Rule: A folder in which there is nothing to run fails the tests

    Scenario: A folder with no feature files is reported at the test
      Given a folder with no feature files
      When the tests run
      Then the tests report a problem at:
        | file               | line | the message mentions |
        | FeatureSpecs.swift | 1    | No scenarios found   |

    Scenario: A folder that isn't there is reported by its name
      Given a folder that isn't there
      When the tests run
      Then the tests report a problem at:
        | file               | line | the message mentions      |
        | Features           | 1    | The folder can't be read. |
        | FeatureSpecs.swift | 1    | No scenarios found        |

    # A folder with no scenarios at all is reported, but not one file among others. It may be empty, or have a `#` before
    # every line. Should each file need a scenario?
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/7
    @undecided
    Scenario: A file whose scenarios are all commented out isn't noticed when another file has one
      Given the file "off.feature":
        """
        # Feature: Switched off for now
        #   Scenario: Apples
        #     Given a basket of 5 apples
        """
      And the file "on.feature":
        """
        Feature: On
          Scenario: Apples
            Given a basket of 5 apples
        """
      When the tests run
      Then the test cases are:
        | test case           | result |
        | on.feature:2 Apples | passed |
      And the tests report no problem
