Feature: Scenarios that aren't finished, or that nobody has decided on

  Two tags say that a scenario isn't the last word. `@wip` is for what should happen and doesn't yet. `@undecided` is for
  what happens today, when nobody has said whether it should.

  Background:
    Given the step definitions:
      | phrase                      | what it does                                |
      | a basket of {int} apples    | puts that many apples in the basket         |
      | {int} are left              | checks that so many are there               |
      | #expect finds {int} of them | checks that so many are there, with #expect |

  Rule: A scenario tagged `@wip` may fail without failing the tests

    Scenario: Of two scenarios that fail, only the one without the tag is a problem
      Given the file "ripening.feature":
        """
        Feature: Ripening
          @wip
          Scenario: Apples grow back
            Given a basket of 0 apples
            Then 1 are left

          Scenario: Apples vanish
            Given a basket of 1 apples
            Then 0 are left
        """
      When the tests run
      Then the test cases are:
        | test case                           | result              |
        | ripening.feature:3 Apples grow back | failed, as expected |
        | ripening.feature:7 Apples vanish    | failed              |
      And the tests report a problem at:
        | file             | line | the message mentions |
        | ripening.feature | 9    | Apples vanish        |

    Scenario: The tag covers every scenario of the feature it is on, or only the rows of the examples it is on
      Given the file "feature.feature":
        """
        @wip
        Feature: Not started
          Scenario: Apples grow back
            Then 1 are left
        """
      And the file "rows.feature":
        """
        Feature: Partly done
          Scenario Outline: <count> apples
            Then <count> are left

            Examples:
              | count |
              | 0     |

            @wip
            Examples: Not yet
              | count |
              | 1     |
        """
      When the tests run
      Then the test cases are:
        | test case                          | result              |
        | feature.feature:3 Apples grow back | failed, as expected |
        | rows.feature:7 0 apples            | passed              |
        | rows.feature:12 1 apples           | failed, as expected |
      And the tests report no problem

  Rule: Once a scenario tagged `@wip` passes, the tests fail until the tag is taken off

    Scenario: A finished scenario is reported at its own line, and says what to do
      Given the file "ripening.feature":
        """
        Feature: Ripening
          @wip
          Scenario: An apple is there
            Given a basket of 1 apples
            Then 1 are left
        """
      When the tests run
      Then the tests report a problem at:
        | file             | line | the message mentions          |
        | ripening.feature | 3    | It passes now: take @wip off. |

    # SwiftGherkin sees only what a step throws, and Swift Testing's `#expect` doesn't throw. So the check fails the tests,
    # and the message says that the scenario passes. The README says that a step fails by throwing, but doesn't warn
    # about `#expect`, which most Swift tests use. Should it work in a step, or should the README say not to use it?
    # https://github.com/Joseph-Cursio/SwiftGherkin/issues/8
    @undecided
    Scenario: A scenario whose check uses #expect is said to pass, though the check failed
      Given the file "ripening.feature":
        """
        Feature: Ripening
          @wip
          Scenario: Apples grow back
            Given a basket of 0 apples
            Then #expect finds 1 of them
        """
      When the tests run
      Then the tests report a problem at:
        | file             | line | the message mentions          |
        | MySteps.swift    | 3    | basket.fruit.count            |
        | ripening.feature | 3    | It passes now: take @wip off. |

  Rule: A scenario tagged `@undecided` runs like any other, and its name says so

    Scenario: An undecided scenario that fails is a problem, and its test case is marked
      Given the file "peeling.feature":
        """
        Feature: Peeling
          @undecided
          Scenario: Peeled apples count
            Given a basket of 1 apples
            Then 1 are left

          @undecided
          Scenario: Eaten apples count
            Then 1 are left
        """
      When the tests run
      Then the test cases are:
        | test case                                          | result |
        | peeling.feature:3 Peeled apples count [@undecided] | passed |
        | peeling.feature:8 Eaten apples count [@undecided]  | failed |
      And the tests report a problem at:
        | file            | line | the message mentions |
        | peeling.feature | 9    | Eaten apples count   |
