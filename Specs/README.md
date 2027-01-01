# Specs: living documentation

What SwiftGherkin does, written as Gherkin scenarios that SwiftGherkin itself runs as tests, so the documentation can't quietly become wrong.

**Status: executed by `swift test`.** Every scenario is a test case of the `GherkinSpecs` target. [OUTCOMES.md](OUTCOMES.md) says what each feature is for, and what is missing.

**The unit tests in `Tests` still have to pass too.** If the runner broke so that every step passed, nearly every scenario here would pass with it. The unit tests don't go through the runner to say what is right, so they would notice.

## Running them

```
swift test --filter '^GherkinSpecs\.'
```

A run that passes reports many known issues. Most are failures that a scenario makes on purpose, to show what is reported. The rest are the scenarios tagged `@wip`.

## Layout

```
Specs/
  README.md      this file
  STEPS.md       the step vocabulary: every phrase a feature may use, and what it means
  OUTCOMES.md    what a developer should be able to do, the features behind each outcome, and what is missing
  Features/
    running/     which scenarios run, and how
      scenarios.feature          a folder of files, a test case for each scenario
      outlines.feature           a test case for each row of examples
      nothing_checked.feature    slips that would let a scenario pass with nothing checked
    writing/     what a feature file may say
      keywords.feature           the keywords, and files in other languages
      steps.feature              how a step finds its code, and the values, text and tables that the code is given
    results/     what you are told
      failures.feature           when a scenario fails
      missing_steps.feature      when a step has no definition, or two
      work_in_progress.feature   `@wip` and `@undecided`
    adding/
      dependencies.feature       what the people who use your package have to download
  GherkinSpecs/  the GherkinSpecs target: the step definitions, and the tests that run every feature
```

Most scenarios write the feature files of a small project, run them, and look at what was reported. [STEPS.md](STEPS.md) explains how. The ones in `adding/` run `swift package`, so they need a Mac or Linux.

## Reading a feature

- A `Rule:` groups the scenarios that show one rule.
- `@wip` marks a scenario that says what should happen and doesn't yet. `@undecided` marks one that says what happens today, when nobody has decided whether it should. The comment above the tag says more, and links to the issue.

To list them, including those inside the small project's files:

```
grep -rn -B1 -A1 -E '@(wip|undecided)$' Specs/Features
```

## What has no scenario

- What Xcode shows. The scenarios check the file and line that a failure is given, not that Xcode opens it there.
- That scenarios run at the same time as each other.
- The finer points of reading a file, such as Windows line endings, and the wording of every error. The unit tests have those.
- The functions that the README doesn't mention, such as `DataTable.hashes()`.
