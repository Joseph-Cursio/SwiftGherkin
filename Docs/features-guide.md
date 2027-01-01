# Writing features

A feature says what a project does, as examples that run as tests. This guide covers what deserves one, how to write it so that a reader can follow it without the code, and how to write it so that the test can really fail.

**The short version.** Write the rule first, as a sentence that could be false. Give each scenario a title that states its result. Take the expected result from the docs or a decision, not from what the code happens to do. Make sure that every "nothing happens" could have failed.

It goes with [Writing an outcomes page](outcomes-guide.md). That guide says why a feature matters to a user, and this one says how to write it. How to run features is in the [README](../README.md). It is drawn from the features of 17 repos that use the same conventions, and its examples are taken or adapted from them. For a small set to read in full, see [SwiftGherkin's own features](../Specs/README.md).

## What is standard, and what is ours

| Part | Where it comes from |
|---|---|
| `Feature`, `Rule`, `Background`, `Scenario`, `Scenario Outline`, `Examples`, `Given`, `When`, `Then`, and tags and comments in general | Gherkin itself |
| Scenarios that run as tests and serve as the documentation | Common practice, often called living documentation or specification by example |
| `@wip` | A common convention. Here it has an exact meaning, given [below](#say-where-the-expected-result-comes-from). |
| `@undecided` | Ours |
| The issue link above a tag, and the list of phrases in `STEPS.md` | Ours |
| An outcomes page, with its gaps and issue links | Ours, though starting from a goal and working down to features is a familiar idea |

**Where we differ from usual practice.** Gherkin comes from behaviour-driven development, where people agree on examples *before* the code is written. Most of these features describe code that was already there. That makes good documentation, but it has a risk: a scenario written by watching the code can record a bug as if somebody had meant it. Much of this guide is about avoiding that.

Tests like that have a name: *characterization tests*, from Michael Feathers' *Working Effectively with Legacy Code*. They record what the code does now, right or wrong, as a safety net while you change it. An `@undecided` scenario is one that admits it, and asks what the right answer is.

## The words

| Word | What it is | Example |
|---|---|---|
| **Outcome** | Something a user wants. It stays true for years. | I don't lose work. |
| **Epic** | A large piece of work, finished when it is delivered | Add backups. |
| **Story** | A small piece of work, told from the user's side | As a user, I want to restore a backup, so that I can undo a bad save. |
| **Feature** | A file that describes one thing the project does. In planning tools the word often means a piece of work, between an epic and a story. Here it is always the file. | `backups.feature` |
| **Rule** | One statement about what it does, inside a feature | The app keeps 50 backups: the oldest and the 49 newest. |
| **Scenario** | One concrete example of a rule | After the 51st save, the oldest backup is still there and the second oldest is gone. |

Epics and stories are work, and they end. Outcomes, features, rules and scenarios describe the project, and they last. So a scenario isn't a story. One story usually needs several scenarios, and they show when it is done, which is why many teams call them its acceptance criteria. The story is then closed, and the scenarios stay. In the same way, an outcome isn't an epic. It is the reason for one.

You can write features without writing stories at all.

## What deserves a scenario

Write a scenario when a user could notice the result and ask "why did it do that?", and the answer is a rule that somebody chose. Good candidates:

- a rule, its limits and its exceptions;
- what happens to a mistake, such as a wrong flag or a damaged file;
- what is left alone;
- a bug that users met;
- a place where the docs and the code disagree, or where nobody has decided.

Leave it to a unit test when:

- no user could see it, or no real input could reach it;
- you have to explain how the code works before the title makes sense;
- it is the tenth variation of a rule that is already shown;
- it is a list copied from the code. Show one or two of each kind, unless readers will look things up in the list and a test keeps it complete.

Leave out what isn't a promise. If the order of ties is an accident, a scenario that shows it turns it into something you have to keep. Say what you left out, and why, in `Specs/README.md`.

## The shape of a feature

Features go in `Specs/Features`, in a folder for each part of the project. Beside that folder are `Specs/README.md`, which says how to run them and what they leave out, and `Specs/STEPS.md`, which lists the phrases that steps may use.

```gherkin
Feature: Which files count as generated

  The tool looks for code that has been copied. It skips generated files, as nobody edits those by hand. A file is
  generated if a comment near its top says so.

  Rule: Only the first 40 lines are looked at

    Scenario: A marker on line 40 counts
      Given a Swift file with "Do not edit." on line 40 of its header comment
      Then the file is generated: yes

    Scenario: A marker on line 41 doesn't count
      Given a Swift file with "Do not edit." on line 41 of its header comment
      Then the file is generated: no
```

- **The opening** is a few lines that a newcomer can follow: what this part does, why anyone cares, any word or default the scenarios rely on, and what is covered elsewhere. No test reads it, so don't make promises there that no scenario shows.
- **Each `Rule:`** is a full sentence that could be false. "`disabled_rules` turns a rule off, whatever else lists it" is a rule. "Disabled rules" is a topic. Someone who reads only the rules should understand the feature. If the reason for a rule isn't plain, put it in a line or two of ordinary text under the rule, before its first scenario.
- **Under each rule** go the fewest scenarios that would convince someone who doubts it, usually one to five.
- **Length** matters less than this. A long feature still reads well if its rules do. Past about 300 lines, ask whether it is two features, or holds a unit test's table.

## Titles

Say what is true, not what the scenario is about. A test report shows the file, the line and the title, but not the rule, so read each title by itself.

| Weak | Better |
|---|---|
| By default | By default, the files of a nested package aren't checked |
| A hash value | A function that returns a hash value is judged pure |
| Three | Three tests that start to fail, though they don't use the changed module, are suspicious |
| `<code>` is left alone | `<code>` is left alone, as it calls print |

Watch for "it", "too" and "the other one", which point back to the scenario before.

## Steps

- **Given** sets things up, **When** is the one thing that happens, and **Then** says what can be seen afterwards. If nobody does anything, as with a rule about a file's name, leave `When` out.
- **One action to a scenario.** A second `When` is right in two cases: the same input with one option changed, or a story over time, such as "fails, then works again". Otherwise split it, because nothing after the first failure is checked.
- **Use the reader's words:** the screen, the button, the file, the command. For a library, its public names are the reader's words. "When the file is opened" is better than "when it is parsed".
- **Keep the input small,** and make sure that it could happen. Give different things different names, so that a missing one can be told from the rest.
- **Reuse a phrase before you add one.** List every phrase in `STEPS.md`, with what it means to a reader. A test can compare the list with the definitions, as [this one](../Specs/GherkinSpecs/StepsDocumentTests.swift) does.
- **`Background`** is for setup that every scenario needs and none is about. If a scenario has to undo it, don't use it.

## Run the command when the scenario is about what it prints or how it exits

Most steps can call the project's code directly. That is quick, and it is enough for a rule about what the code decides. It isn't enough when the scenario is about what someone sees from outside: what a command prints, the code it exits with, the files it writes, or how it answers a wrong option. There, have the step run the built tool, as a user would:

```gherkin
Scenario: A clone makes the command exit with 2, so that a build can fail on it
  When "swift-clone-detector --format json App1 App2" is run in a terminal
  Then the exit code is 2
```

This one is adapted from [SwiftCloneDetector](https://github.com/Joseph-Cursio/SwiftCloneDetector/blob/main/Specs/Features/command/exit_codes.feature), where a `Background` writes the files in the two folders. A step that called the code behind the command could pass while the command itself ignored an option or exited with 0. The reader can also copy the command and try it.

- **Give each scenario a new folder of its own,** run the tool there, and delete it afterwards. Don't let a step write or delete outside it.
- **Run the tool that was built with the tests,** not one that happens to be installed. If it isn't there, fail and say so.
- **Fail if the tool crashes,** whatever the scenario expects. A crash isn't an exit code that somebody chose.
- **Keep these for the outside.** Each one starts a program, so it is slower. If a rule's cases differ only in what the code decides, show them by calling the code, and run the tool for one or two.

This is for commands. A library's steps already use the real thing when they call its public functions. For an app, call the code behind the screen, and leave what only the screen can show to a UI test.

## Say exactly what is expected

Ask of every `Then`: *what wrong result would still pass?*

- **Give the whole result.** Let a table list everything, in order, so that an extra row fails too. If a step checks only part, its words should say so, as in "the message mentions". The title mustn't promise more than the steps check: "A file that sets nothing keeps every default" needs all the defaults, not one of them.
- **Quote a message in full only if its wording matters.** Otherwise check the parts that a user needs, such as the file's name and what to do next.
- **Say why something was refused.** "It is refused" passes for any refusal, even one caused by a mistake in the setup.
- **Avoid "doesn't say X".** It passes for every other wrong message, and for ever once X is reworded.
- **Don't compare the code with itself.** "Every default rule runs" can't fail if the list of default rules comes from the same code. Write the names out once.
- **Show a limit from both sides,** with the nearest two values: 40 and 41, not 10 and 100.
- **See it fail once.** When the code is already there, a new scenario passes the first time, which proves little. Break the code on purpose, or change the expected result, and check that it fails for the reason you expect.

## When nothing should happen

Many scenarios are negative ones: something is refused, ignored or left as it was. They matter as much as the ones where all goes well, and they are the easiest to get wrong, because they also pass when the project is broken. If the restore button did nothing at all, "cancelling a restore leaves the file unchanged" would still be green.

So show that something could have happened. There are two ways. The first is to put something in the same scenario that does happen. This example is from a tool that removes calls, to see whether a test notices:

```gherkin
Scenario: A call on a lock is left alone, as a later call could wait for ever
  Given the Swift file:
    """swift
    let lock = NSLock()
    func update() {
        lock.lock()
        write()
    }
    """
  When RemoveSideEffects looks for mutants
  Then the changes are:
    | before  |
    | write() |
```

`write()` is still found, so the tool did look at this function. The second way is to pair the scenario with one that differs in a single detail, and where the thing does happen.

An **abuse case** is the same idea for security: something that somebody tries and shouldn't manage, such as reading another user's file. Write it as an ordinary scenario in which the attempt is refused, beside one in which the owner succeeds.

## Say where the expected result comes from

For each scenario, ask who says that this is the right result.

| Who says so | What to write | Tag |
|---|---|---|
| The docs or a decision, and the project does it | That result | None |
| The docs or a decision, and the project doesn't do it | What **should** happen | `@wip` |
| Nobody yet | What happens **today** | `@undecided` |

A scenario with no tag means "this is meant to be so". Don't let today's behaviour pass for a decision.

**`@wip`** isn't expected to pass yet. Its failure is a known issue, and once it passes, the test fails until you take the tag off. The runner takes any failure for the known one, even a step that no definition matches, so check once that it fails at the `Then` you mean. The scenario says what should happen, so the comment says what happens today:

```gherkin
# `var width, height: Int` declares two properties. Today only `height`, which the type is written at, is there.
# https://github.com/Joseph-Cursio/SwiftUMLStudio/issues/340
@wip
Scenario: Several properties can share one type
```

**`@undecided`** runs like any other scenario. The comment says what is odd or what the docs say, then asks one question:

```gherkin
# A line `// property-law-suppress: <test>` keeps that test from being written again. With a reason after the name, the
# reason is read as part of the name, so the test comes back, and the reason is lost. The README shows the line with a
# name only. Should a reason be allowed after it?
# https://github.com/Joseph-Cursio/SwiftPropertyLaws/issues/129
@undecided
Scenario: A suppression line that ends with a reason doesn't count, and is deleted
```

- Put the issue's full link on a line of its own, just above the tag. A reader can click it, and one search lists them all: `grep -rn -B1 -A1 -E '@(wip|undecided)' Specs/Features`. A list kept by hand goes stale.
- Put the scenario beside the rule it belongs to, not under a rule called "Known problems".
- If only some rows of an outline are in doubt, move them to an `Examples:` block of their own and tag that.
- When a question is settled, take the tag off, and change the scenario if the answer isn't what happens today.

This test, in the target that runs the features, fails for a tag that has no issue link above it:

```swift
import Foundation
import Testing

struct OpenScenarioTests {
    @Test
    func everyOpenScenarioLinksToItsIssue() throws {
        let features = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Features")
        let files = try FileManager.default.subpathsOfDirectory(atPath: features.path)
            .filter { $0.hasSuffix(".feature") }
        #expect(!files.isEmpty, "No features found in \(features.path)")

        for file in files {
            let text = try String(contentsOf: features.appendingPathComponent(file), encoding: .utf8)
            // The tags and comments since the last line that is neither.
            var above: [String] = []
            // What closes the doc string being read. A tag inside one belongs to the example, not to this file.
            var docStringEnd: String?
            for (index, rawLine) in text.components(separatedBy: "\n").enumerated() {
                let line = rawLine.trimmingCharacters(in: .whitespaces)
                if let end = docStringEnd {
                    docStringEnd = line == end ? nil : end
                    continue
                }
                docStringEnd = ["\"\"\"", "```"].first { line.hasPrefix($0) }
                guard line.hasPrefix("#") || line.hasPrefix("@") else {
                    above = []
                    continue
                }
                above.append(line)
                let tags = line.hasPrefix("@") ? line.components(separatedBy: " ") : []
                guard tags.contains("@wip") || tags.contains("@undecided") else { continue }
                let hasLink = above.contains { $0.contains("/issues/") }
                #expect(hasLink, "\(file):\(index + 1) has no issue link above its tag")
            }
        }
    }
}
```

It expects to be in `Specs/<YourSpecs>/`, beside `Specs/Features`. It passes over the text under a step, as that may be a feature file of its own, with tags that are part of the example. The `grep` above lists those tags too.

## Outlines

Use a `Scenario Outline` when the rows are values of one rule, and the title reads as a sentence for each of them:

```gherkin
Scenario Outline: Signals weighing <total> in all make a <tier> suggestion
  Given a suggestion whose signals weigh <total> in all
  Then its tier is <tier>, shown by default: <shown>

  Examples: The lowest total of a tier, and the highest of the tier below
    | total | tier     | shown |
    | 75    | Strong   | yes   |
    | 74    | Likely   | yes   |
    | 40    | Likely   | yes   |
    | 39    | Possible | no    |
```

- Give each `Examples:` block a title that says what its rows show, as in "A score equal to the threshold meets it, and one below it doesn't".
- Write separate scenarios when the rows show different rules, when a whole step would come from the table, or when one row needs an explanation of its own.
- If a column is only a note for the reader and nothing checks it, say so.

## Comments

Use one where the result looks odd, to say what would go wrong otherwise:

```gherkin
# Without this, the replay would run the default order, pass, and seem to say that the race is gone.
Scenario: A replay that leaves out the scheduling option is refused
```

Leave out type names, line numbers, dates, counts, and which unit tests exist. They go stale, and nothing notices. History belongs in the commit message.

## Working with an agent

An agent that has just read the code will describe the code. Ask it for:

- **the rules first,** each with where it is promised, and read them before it writes any scenarios;
- **a separate list** of the results it could find no source for. Those are your `@undecided` scenarios;
- **a check of every "nothing happens" scenario,** by breaking the code on purpose and seeing that it fails.

## Before you merge

1. Read only the rules. Do they explain the feature?
2. Read only the titles. Does each make sense alone, and say a result?
3. For each `Then`, what wrong result would still pass? If it is about what a command prints or how it exits, does the step run the real command?
4. Have you seen each new scenario fail?
5. Does each limit have both sides, and each "nothing happens" a partner?
6. Does every result come from the docs or a decision, or have a tag?
7. Is the feature listed on the [outcomes page](outcomes-guide.md), if the project has one?

## Template

```gherkin
Feature: <What the project does here, in a few words>

  <Two to five lines: what it is for, the words the scenarios use, and what is covered elsewhere.>

  Rule: <A sentence that could be false>

    Scenario: <The result, with the reason if it is short>
      Given <the smallest setup that could really happen>
      When <the one thing that happens>
      Then <everything that can be seen afterwards>

    Scenario: <The same with one detail changed, and the other result>
      Given <...>
      When <...>
      Then <...>
```
