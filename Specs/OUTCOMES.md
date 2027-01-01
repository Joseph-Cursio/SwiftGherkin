# Desired outcomes

What a developer should be able to do with SwiftGherkin, the features that serve each outcome, and what is missing. **The strongest promise is the second: a scenario that passes has checked what it says. It holds for the slips that the README names, but others still go unseen, and [outcome 2](#2-when-a-scenario-passes-it-has-checked-what-it-says) lists the known ones.** To choose what to do, start with [What to work on next](#what-to-work-on-next).

SwiftGherkin is for Swift developers who want a description of what their project does that can't quietly become wrong. The people who read that description, and may not know Swift, gain from it too.

A *feature* is a file of *scenarios*, examples that run as tests. Each feature is listed once, under the outcome it mainly serves. What falls short has one of these names:

- A **gap** is something the docs promise that no scenario shows. It may work, and may have unit tests.
- A **mismatch** is something the docs promise that the project doesn't do.
- **Not met** is where the project does what its docs say, and that isn't enough.
- An **open question** is one that nobody has decided yet.

**How far to trust this page.** It was written on 1 January 2027, from the README, the two guides, the code, and trying things on a Mac with Swift 6.4.4. An entry that wasn't tried says so. What the README tells a user is what counts as a promise, and it is short, so there are probably more gaps than these.

## What to work on next

The most serious first, as judged from this page on 1 January 2027. The order is a suggestion. The first four let something go unchecked without a word. None stops anyone from using the package.

1. **A misspelt step at the start of a scenario is left out.** `Thne 9 are left`, before any correct step, is read as a description, and the scenario passes without that check. The same happens to `Then:` with a colon. *Decision first:* how close to a keyword must a word be to be refused? `The` is one letter from `Then`, and a description may well start with it. *Fix, small: the parser already checks these lines in one place.* [Issue 13](https://github.com/Joseph-Cursio/SwiftGherkin/issues/13), [outcome 2](#2-when-a-scenario-passes-it-has-checked-what-it-says).
2. **A step can show a table that nothing checks.** If the step's code never asks for the table or text under it, the step passes, and a reader believes what the table says. *Decision first:* should such a step fail? *The runner would have to know what the code asked for. Size not judged.* [Issue 12](https://github.com/Joseph-Cursio/SwiftGherkin/issues/12), [outcome 2](#2-when-a-scenario-passes-it-has-checked-what-it-says).
3. **A misspelt column name in an outline isn't noticed.** The step gets the name instead of the value, and a step that doesn't compare it with anything passes. *Decision first:* should an outline be refused when a name in angle brackets has no column? Some text has angle brackets of its own. *Fix, small: when an outline ends, the parser has its steps and its table at hand.* [Issue 10](https://github.com/Joseph-Cursio/SwiftGherkin/issues/10), [outcome 2](#2-when-a-scenario-passes-it-has-checked-what-it-says).
4. **Scenarios can be left out of a run.** It happens to a file whose scenarios are all commented out, to a scenario all in lower case at the top of a file, and to a file with a mistake when the project left out one of the README's two tests. *Decision first:* should every file have to give at least one scenario? That answers the first, and part of the second. Issues [7](https://github.com/Joseph-Cursio/SwiftGherkin/issues/7), [6](https://github.com/Joseph-Cursio/SwiftGherkin/issues/6) and [11](https://github.com/Joseph-Cursio/SwiftGherkin/issues/11), [outcome 2](#2-when-a-scenario-passes-it-has-checked-what-it-says).
5. **An unfinished scenario can be told that it passes when its check has just failed.** It happens when a step checks with `#expect`, as most Swift tests do. The tests do fail, so it is noticed, but the advice is wrong. *Decision first:* should `#expect` work in a step, or should the README say not to use it? *The second is small: a sentence.* [Issue 8](https://github.com/Joseph-Cursio/SwiftGherkin/issues/8), [outcome 5](#5-i-can-write-down-what-doesnt-work-yet-and-im-told-when-it-does).

## 1. What I wrote about my project is checked each time its tests run

- **Features:** [scenarios](Features/running/scenarios.feature) and [outlines](Features/running/outlines.feature).
- **Gap:** that [scenarios run at the same time](../README.md#using-it).
- **Not met:**
  - Features run only as tests. There is no command that runs them, or checks that they can be read.
  - There is nowhere to put code that runs before or after each scenario. Each scenario gets a new world instead, and the world's `deinit` can clean up, as it does in [these specs](GherkinSpecs/SpecWorld.swift). The README doesn't mention this.

## 2. When a scenario passes, it has checked what it says

- **Features:** [nothing_checked](Features/running/nothing_checked.feature).
- **Open questions:** each of these passes today without a word. Should it?
  - A step whose keyword [is misspelt or has a colon](https://github.com/Joseph-Cursio/SwiftGherkin/issues/13), such as `Thne` or `Then:`, when it comes before the first correct step of a scenario or background, or under `Examples:`.
  - A step with a [table or text that its code never asks for](https://github.com/Joseph-Cursio/SwiftGherkin/issues/12).
  - An outline with [a misspelt column name](https://github.com/Joseph-Cursio/SwiftGherkin/issues/10).
  - A file [with no scenarios](https://github.com/Joseph-Cursio/SwiftGherkin/issues/7), when another file has some.
  - A scenario [all in lower case](https://github.com/Joseph-Cursio/SwiftGherkin/issues/6), straight under `Feature:` or `Rule:`.
  - A file with a mistake, when a project [leaves out the README's first test](https://github.com/Joseph-Cursio/SwiftGherkin/issues/11).
- **Not met:**
  - A scenario with only `Given` steps passes, though it checks nothing.
  - Inside the folder of features, a folder that is a link to another one is left out.
  - If the runner counted failed steps as passed, these features would hardly notice. Tried: of all these scenarios, only one failed, which is tagged `@wip`. The [unit tests](../Tests) did notice, which is why they have to stay.

## 3. When a scenario fails, I see where and why

- **Features:** [failures](Features/results/failures.feature).
- **Gap:** that [Xcode opens the feature](../README.md#whats-in-it) at the failing line. Not tried in Xcode. On the command line the file's name and the line are printed.
- **Not met:**
  - A report names a file without its folder. Two files with the same name in different folders can't be told apart on the command line.
  - After a fix, you can't run only the scenario that failed from the command line. Tried with `swift test --filter` and its line, and then its name: no test was found.

## 4. I can write the scenario first, and be told what code it needs

- **Features:** [missing_steps](Features/results/missing_steps.feature).
- **Mismatch:** a step that no definition matches is meant to fail [with a definition to start from](../README.md#using-it). For a step such as `the basket's lid isn't shut`, the words between the two apostrophes [are taken for quoted text](https://github.com/Joseph-Cursio/SwiftGherkin/issues/9), and the phrase is nonsense.

## 5. I can write down what doesn't work yet, and I'm told when it does

- **Features:** [work_in_progress](Features/results/work_in_progress.feature).
- **Open question:** should [`#expect` work in a step](https://github.com/Joseph-Cursio/SwiftGherkin/issues/8)? Today its failure isn't seen as the step's, so a `@wip` scenario fails the tests and is said to pass.
- **Not met:**
  - Any failure of a `@wip` scenario counts as the one that was expected, even a step with no definition. The [features guide](../Docs/features-guide.md#say-where-the-expected-result-comes-from) says to check this once by hand.
  - Nothing tells you that a `@wip` or `@undecided` scenario links to an issue that has been closed.

## 6. I can describe my project in words that its readers would use

- **Features:** [keywords](Features/writing/keywords.feature) and [steps](Features/writing/steps.feature).
- **Not met:** the README [says most of this](../README.md#how-much-of-gherkin-it-reads), but not that you can't add a kind of parameter.
  - Only English keywords are read.
  - A phrase has no optional part. "1 apple is left" and "2 apples are left" need a definition each.
  - There are four kinds of parameter, and no way to add one, such as a colour or a date.

## 7. I can add it to my package without trouble for me, or for the people who use mine

- **Features:** [dependencies](Features/adding/dependencies.feature).
- **Gap:** that [the README's example](../README.md#using-it) works as it stands. Tried by hand with version 0.1.0: its code was copied into a new package, and the scenarios ran.
- **Not met:**
  - The README tells you how to add it to a package, and says nothing about an app that is an Xcode project. Not tried.
  - `Package.swift` allows iOS, tvOS, watchOS and visionOS, and the tests run [only on macOS and Linux](../README.md#development). The library was built for the iOS Simulator, and no test was run there. The README's way of finding the features uses the place of the source file, which a phone doesn't have. That comes from reading the code.
  - There are no release notes, and `from: "0.1.0"` accepts every version below 1.0. So an update can refuse a file that was fine before, and nothing will have said so.

## 8. I know how to write features that are worth having

- **Features:** none. The two guides serve this: [Writing features](../Docs/features-guide.md) and [Writing an outcomes page](../Docs/outcomes-guide.md). These features and this page were written with them.
- **Not met:** the tests that the guides give, which keep the page complete and ask for an issue link above each tag, are code to copy. So each project has its own copies, and a correction here doesn't reach them.

## Decisions taken for now

The project's owner said to go with these guesses. They are easy to change.

- **Who is it for?** Other Swift developers too, not only the owner's projects. So it has a page of its own, though a short one.
- **Are the two guides part of the product?** Yes, with an outcome of their own, the eighth.
