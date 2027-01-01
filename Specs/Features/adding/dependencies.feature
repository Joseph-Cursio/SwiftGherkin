Feature: What a package takes on when its features run with SwiftGherkin

  The README has you add SwiftGherkin for a test target only, so that the people who use your package never download
  it. Here `Basket` is your package, and `App` is one that uses it. Each scenario asks Swift Package Manager itself.

  Rule: A package that uses SwiftGherkin only in a test target doesn't pass it on

    Scenario: An app needs only the package whose test target uses SwiftGherkin
      Given a package Basket whose test target uses SwiftGherkin
      And a package App that depends on Basket
      When Swift Package Manager works out what App needs
      Then it needs the packages:
        | Basket |

    # The same app, to show that SwiftGherkin would be listed if it were passed on.
    Scenario: An app also needs SwiftGherkin when the library it depends on uses it
      Given a package Basket whose library uses SwiftGherkin
      And a package App that depends on Basket
      When Swift Package Manager works out what App needs
      Then it needs the packages:
        | Basket       |
        | SwiftGherkin |

  Rule: SwiftGherkin needs no other package

    Scenario: A package whose test target uses SwiftGherkin needs that one package
      Given a package Basket whose test target uses SwiftGherkin
      When Swift Package Manager works out what Basket needs
      Then it needs the packages:
        | SwiftGherkin |
