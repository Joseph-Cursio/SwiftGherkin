# Step vocabulary

Every phrase that the features in `Features/` may use, and what it means to a reader. Use one of these before you add another. `GherkinSpecs/StepsDocumentTests.swift` fails when this list and the definitions differ.

The features run SwiftGherkin on **a small project**: a folder of feature files with step definitions of its own, about a basket of fruit. Each scenario writes the files it needs in a folder of its own, runs them as the [README](../README.md#using-it) tells a project to, and looks at what came out. So there are two sets of steps, and only the first is listed here in full:

- the steps of the features, in `GherkinSpecs/GherkinSteps.swift` and its extensions;
- the steps of the small project, which each feature defines in a table.

A phrase is literal text with the parameters `{int}`, `{float}`, `{word}` and `{string}`, as in [any project that uses SwiftGherkin](../README.md#how-much-of-gherkin-it-reads).

## Setting up the small project

| Phrase | Means |
|---|---|
| `the step definitions:` | A table with a row for each step definition of the small project: its `phrase`, and `what it does`, in the words below. The first is taken to be on line 1 of `MySteps.swift`, the second on line 2, and so on. |
| `the file {string}:` | A file in the small project's folder of features, with the text under the step. The name may have folders in it. |
| `a folder with no feature files` | The folder holds only `notes.txt`. |
| `a folder that isn't there` | Nothing has made the folder. |

What a step definition of the small project can do. Each scenario there starts with an empty basket:

- *puts that many apples in the basket*, *takes that many out*, or *checks that so many are there*, with the number in the step;
- *puts the fruit in its table in the basket*, or *checks that the basket holds the fruit in its table*, in the table's order;
- *checks that so many are there, with #expect*: the same check, with Swift Testing's `#expect` and not SwiftGherkin's `expectEqual`;
- *keeps what it is given*, so that the feature can look at it;
- *throws an error of its own*, called `handleBroke`.

## Running it

| Phrase | Means |
|---|---|
| `the tests run` | Both of the README's tests run: the one that checks that every file parses, and the one that runs each scenario. What they report is collected, so it doesn't fail the scenario that is looking at it. |
| `the tests run, without the README's test that every file parses` | Only the one that runs each scenario. |

## What came out

The tables list everything, in order, so a row too many fails as well as one too few.

| Phrase | Means |
|---|---|
| `the test cases are:` | A table with each `test case`, by the name a test report gives it, and its `result`: *passed*, *failed*, or *failed, as expected* for a `@wip` scenario that isn't finished. |
| `there are no test cases` | No scenario ran. |
| `the steps went:` | A table with each `step` of every scenario and its `result`: *passed*, *failed*, *didn't run*, *has no definition* or *has two definitions*. |
| `the tests report no problem` | Nothing failed the tests. |
| `the tests report a problem at:` | A table with the `file` and `line` of everything that failed the tests, and a part of what its message says. `FeatureSpecs.swift` is the small project's test, not a feature file. |
| `the one problem's message is:` | One thing failed the tests, and its whole message is the text under the step. |
| `the phrases to start from are:` | A table with each `step` that no definition matches, and the `phrase` in the definition suggested for it. |
| `the steps were given:` | A table with the kind and value of each parameter given to the steps that keep what they are given. |
| `the step was given the lines:` | One step kept what it was given. The table has the lines of the text that was under it, in quotes so that spaces show. |
| `the step was given a table with the rows:` | One step kept a table. The text under this step has its rows, one to a line, with a comma between cells. |

## Packages

These ask Swift Package Manager itself, by running `swift package show-dependencies`.

| Phrase | Means |
|---|---|
| `a package Basket whose test target uses SwiftGherkin` | A package set up as the README says. It depends on this checkout of SwiftGherkin by its path. |
| `a package Basket whose library uses SwiftGherkin` | The same, except that its library uses SwiftGherkin and its tests don't. |
| `a package App that depends on Basket` | Another package, whose one dependency is Basket. |
| `Swift Package Manager works out what {word} needs` | Runs it in the package of that name. |
| `it needs the packages:` | A table of every package that it needs, and that those need in turn, by name. |
