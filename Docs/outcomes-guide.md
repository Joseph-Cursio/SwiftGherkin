# Writing an outcomes page

An outcomes page, `Specs/OUTCOMES.md`, groups a project's feature files by what they let a user do. The specs' README lists features by how the code is arranged. This page answers the other question: *what can I do with this, and what is missing?*

**Each page is about its own repo.** Its outcomes, gaps and issues come from that repo's users, docs and features, and aren't copied from another page. Only the method below is common.

**Describing what is already done is enough.** A page needs only four things: who the project is for, its outcomes, the features that serve each one, and what is known to be missing. If you use it to choose your work, add a short list of [what to work on next](#what-to-work-on-next). The rest of this guide is optional, or is about keeping the page true.

How to write the features themselves is in [Writing features](features-guide.md), which also explains how an outcome differs from an epic, a story and a scenario.

Three finished examples: [SwiftMutator](https://github.com/Joseph-Cursio/SwiftMutator/blob/main/Specs/OUTCOMES.md), a command-line tool, [SwiftLint Rule Studio](https://github.com/Joseph-Cursio/SwiftLintRuleStudio/blob/main/SwiftLintRuleStudioCore/Specs/OUTCOMES.md), an app, and [SwiftGherkin](../Specs/OUTCOMES.md) itself, a library with a shorter page. The first two use the optional parts too.

## Steps

1. **Say who it is for,** in one sentence. For a library, that is the developer who calls it. If a second, smaller group uses it too, give them a line there, not an outcome, unless you want to plan work for them.
2. **Write the outcomes before you open the feature files.** Start from what that person wants, then read the README and the user docs for promises you left out. Working back from the features only describes the code again.
3. **Ask once more, "what else would someone want from this?"** Look at what a user would notice only when it goes wrong.
   - For an app or a command: what does it leave behind, can it be undone, and are things getting better over time?
   - For a library or a testing tool: can I trust the answer, can I repeat a failure, what does it cost to run, and what does an upgrade change?
4. **Place each feature** under the one outcome it mainly serves. If it also helps another, mention it there in words. If a feature fits nowhere, either an outcome is missing, an outcome is worded too narrowly, or the feature is about how the code works.
5. **List what is missing** (see [What falls short](#what-falls-short)). An outcome with no features stays on the page and says "none". It is often the most useful line there.
6. **Check every claim** against its source (see [Claims](#claims)).
7. **Say what to work on next,** if the page is meant to help someone choose (see [What to work on next](#what-to-work-on-next)).
8. **Link the page** from the specs' README, and add [the test](#keeping-it-true).

The project's owner decides the outcomes. A draft can come from anyone, or from an agent, but the owner agrees the list before the rest is written.

## What makes a good outcome

- It is what someone wants, in their words: "I don't lose work", not "Backup support".
- It would still be true if the project were written again in another way.
- Someone could tell whether they had got it. That is hard where the outcome is about finding mistakes, because nobody sees the ones that were missed. There, say what would count as evidence.
- It is one want. If its features fall into two groups that different people would ask for, split it. If you can't say which of two outcomes a feature belongs under, join them.
- There are few enough to remember. The three examples have eight or nine.

### Weak outcomes, and better ones

| Weak | Better | What was wrong |
|---|---|---|
| Backup support | I don't lose work | It names a part of the app. Nobody wants a backup for its own sake. |
| Mutation operators | I can see what my tests would let through | It is a word from inside the project. |
| The app is reliable | My config keeps working when SwiftLint changes | It fits any project, so nothing could show that it isn't met. |
| I can filter, sort and export violations | I can work through the violations that matter | It lists controls. The better one still holds if the controls change, and shows what else is needed. |

The better ones are real, from the first two example pages.

### The outcomes that are easy to miss

People ask for what a project does. They seldom ask for what it shouldn't do, until it does. SwiftMutator's page first had six outcomes. Asking step 3's question added three more: a run leaves my project and my Mac as it found them, I can tell whether my tests are getting better over time, and I can see what my property tests add. None of the three has a feature yet, so reading the features would never have found them.

Getting started is another. The people who write the docs did it long ago, so check it as someone new would: from the README to a first useful result.

## What falls short

| Word | Meaning | Where it goes |
|---|---|---|
| **Gap** | The docs promise it, and no scenario shows it. It may work, and may have unit tests. | On the page |
| **Mismatch** | The docs promise it, and the project doesn't do it. A scenario tagged `@wip` often marks one. | On the page, with an issue |
| **Not met** | The project does what its docs say, and that isn't enough for the outcome. | On the page, with an issue if you mean to change it |
| **Open question** | Nobody has decided what it should do. A scenario tagged `@undecided` marks one. | On the page if the answer changes what the outcome promises |

### How to look for gaps

1. Go through the README and the user docs one heading at a time, and write down each thing they say a user can do or will see.
2. For each one, search the features for a scenario that shows it. Search by what it does as well as by its name, because a scenario may use other words.
3. If a scenario shows it, there is nothing to list. If it shows only part, list the part that is missing.
4. If no scenario does, [try it yourself](#try-it-yourself). That tells a gap from a mismatch.
5. If the promise depends on another service, such as GitHub or an app store, read [that service's own docs](#promises-about-other-services) too, even if a scenario seems to show it.
6. Look through the open issues, and the scenarios tagged `@wip` and `@undecided`, for what the docs don't mention.

Leave out the small ones. A page that lists every missing detail hides the gaps that matter.

#### Try it yourself

Do what the docs say, as a user would: run the command, open the screen, or call the function from a small program. The code shows what somebody meant to happen, and it is easy to read it and believe it.

- Try it on a copy of your files or data, or on something small made for this, so that a mistake costs nothing.
- Go past the first example in the README. Do the thing twice, change something in between that shouldn't matter, and see whether the answer stays the same.
- Keep what you typed and what came back. They go into the issue, or into a scenario.

This showed a problem in [SwiftCloneDetector](https://github.com/Joseph-Cursio/SwiftCloneDetector), which finds copied code and can keep a list of the copies a project already has. Adding a file that had nothing to do with a listed copy could make the tool [report that copy as new](https://github.com/Joseph-Cursio/SwiftCloneDetector/issues/56), and so fail the build.

If you can't try it, read the code, and say on the page that it wasn't tried.

#### Promises about other services

"GitHub shows the results on your pull request" is a promise that your project can't keep alone. Your own code and tests show only what it sends. What happens next is in the other service's docs, so read those, and link to the part that settles it.

If their docs disagree with yours, that is a sign of a mismatch, not proof of one. Try it if you can. If you can't, say where the claim comes from and that it hasn't been tried, as [SwiftCloneDetector's page](https://github.com/Joseph-Cursio/SwiftCloneDetector/blob/main/Specs/OUTCOMES.md) does for its reports to GitHub. Look again from time to time, because the other service can change and no test of yours will notice.

### How to tell them apart

Ask these in order, and stop at the first "no":

1. *Has someone decided what it should do?* If not, it is an open question.
2. *Does the project do what its docs say?* If not, it is a mismatch.
3. *Does a scenario show it?* If not, it is a gap.
4. *Is that enough for the outcome?* If not, the outcome is not met.

From SwiftLint Rule Studio's page:

- **Gap:** cancelling a preview changes nothing. The reference says so, and no scenario shows it.
- **Mismatch:** the docs promise a preview before a save, and three screens save without one. It has an issue.
- **Not met:** someone new can't get from the README to their own project's violations, because the latest release has no app to download.

### What to put on the page

- **What counts as a promise:** what the README and the user docs tell a user. A design document counts only for what it says the user gets, and an old release note only if it is still true. Where two docs disagree, go by the one that users read first, and say that they disagree.
- **Unfinished features:** if many of a feature's scenarios are tagged `@wip`, say so beside it. Otherwise the list looks better than the truth.
- **Long lists:** where an outcome has many issues, name the few that matter most to a user and link to the rest together.
- **Wrong docs** affect every outcome and belong to none, so give them one line near the top of the page.
- **How the gaps were found:** say it on the page. Where the docs promise little, few gaps means little, so write that: "The user docs are short, so there are probably more gaps than these."

## What to work on next

What falls short is spread over all the outcomes, so a reader would have to compare it all to choose. This section does that for them. It goes near the top, before the first outcome, and names the three to five things that matter most, in order.

Put them in this order:

1. **It does harm, or says something false.** A user loses work, or trusts a wrong answer, and may not notice.
2. **It stops people.** They can't get started, or can't use the project at all for something it says it does.
3. **It is a promise that nobody has checked.** Start with the one that would hurt most if it weren't true.
4. **It is missing.** The project works as it says, and that isn't enough.

Within a group, put first what hurts more people, or hurts them more often. A rare problem can go below one from the next group if few people will ever meet it. Say so when it does.

For each one, give:

- **what goes wrong and for whom,** in a sentence that someone who has never seen the code can follow;
- **the kind of work:** a fix, a decision, a feature to write, or a change to the docs;
- **the size,** if you can judge it: *small* for one place in the code or the docs, *medium* for several, *large* for a change to how the project works. Say what the judgement rests on, or leave it out. Don't give days or hours;
- **the decision that comes first,** if there is one, as a question the owner can answer;
- **the links:** its outcome, and its issue.

```markdown
## What to work on next

The most serious first, as judged from this page on 29 December 2026. The order is a suggestion.

1. **Photos can go from the bin early.** Someone who empties the phone's storage loses photos that the guide says are kept for 30 days. *Fix, small: one check before the bin is emptied.* [Issue 12](https://github.com/example/photos/issues/12), outcome 3.
2. **Deleting an album may delete its photos.** *Decision first:* should it? Today it does, and nothing warns you. [Issue 15](https://github.com/example/photos/issues/15), outcome 3.
3. **Nobody has checked an import that is stopped halfway.** The guide says it can be started again. *Feature to write.* Outcome 3.
```

- **Take everything on it from the page.** If something belongs here and isn't under an outcome yet, add it there first.
- **Five is the most.** If everything is urgent, the list doesn't help.
- **If nothing does harm or stops anyone, say so.** That is worth knowing, and the list can start with the next group.
- **The order is the owner's.** The page doesn't know about a release that is due, or what someone feels like doing.
- **Give the date.** This part goes stale before any other, because its items are the first to be fixed. When you finish one, take it off, and ask what is most serious now.

A page can also have a longer list of which features to write, and in what order, near the end. Link to it from here.

## Claims

- Link each gap and mismatch to the place that makes the promise.
- Give a number only with a link to where it was measured, and say how: once or often, on real projects or made-up ones.
- Where nothing was measured, write "Not measured." Don't leave it out.
- Say which claims come only from reading, in your code or in another service's docs, and haven't been tried.
- Before you write "nothing does this" or "no scenario shows this", search by what it does as well as by its name.
- Have someone who didn't write the page, or a fresh agent, try to prove it wrong.

## Issues

The page needs none to be useful. Open one for a mismatch, or for something you mean to do. To work through many gaps, open one tracking issue with a checklist, not one issue for each gap. Link both ways, so the page leads to the issue and the issue to the page.

## Keeping it true

Three things make a page go stale: a new feature file it doesn't list, a renamed file, and a gap that has since been filled.

A test can catch the first two. This one fails for a feature the page doesn't link to, itself or by its folder, and for a link to a feature or folder that isn't there:

```swift
import Foundation
import Testing

struct OutcomesPageTests {
    @Test
    func outcomesPageListsEveryFeature() throws {
        // This file is in Specs/<YourSpecs>/.
        let specs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let page = try String(contentsOf: specs.appendingPathComponent("OUTCOMES.md"), encoding: .utf8)
        let targets = page.components(separatedBy: "](").dropFirst().map { $0.prefix { !")#".contains($0) } }
        let links = Set(targets.map(String.init).filter { $0.hasPrefix("Features/") })
        let files = try FileManager.default.subpathsOfDirectory(atPath: specs.path)
            .filter { $0.hasPrefix("Features/") && $0.hasSuffix(".feature") }
        #expect(!files.isEmpty, "No features found in \(specs.path)")

        for file in files {
            #expect(links.contains { file == $0 || file.hasPrefix($0 + "/") }, "The page doesn't list \(file)")
        }
        for link in links {
            let isThere = files.contains { $0 == link || $0.hasPrefix(link + "/") }
            #expect(isThere, "The page links to \(link), which isn't there")
        }
    }
}
```

If the page is somewhere else, or the test isn't in a folder of its own inside `Specs`, change the line that sets `specs`. The test doesn't notice a feature that is listed under two outcomes, so look for that yourself.

Nothing catches the third, so filling a gap includes taking it off the page. Look at the page again when you:

- add a feature, or take the `@wip` tag off a scenario;
- close an issue that the page links to, above all one under *what to work on next*;
- change what the README promises;
- make a release, if the page says what the latest one does.

This lists the closed issues that the page still links to. It needs [GitHub's command-line tool](https://cli.github.com). Some may be there on purpose, as evidence or history:

```bash
grep -ohE 'https://github\.com/[^/ ]+/[^/ ]+/issues/[0-9]+' Specs/OUTCOMES.md | sort -u | while read -r url; do
  gh issue view "$url" --json state,title,url --jq 'select(.state == "CLOSED") | "\(.url)  \(.title)"' < /dev/null
done
```

Leave out counts such as "the 12 in operators/", which nothing checks.

## Optional parts

Add these where you plan to choose work from the page:

- **Met when:** how you would know that someone has got the outcome, and the evidence so far. Passing scenarios show that the project does what its specs say, not that the outcome is met.
- **How far to trust the evidence:** who measured it, on what, and when.
- **What to write next:** which features to write, in order, with the decisions that have to come first. It goes near the end. [What to work on next](#what-to-work-on-next), near the top, covers work of any kind.

## Working with an agent

An agent can draft the page, but it will tend to describe the code it has just read. What worked when this guide was tried on a library:

- **Have the outcomes drafted without the features.** Give the agent a copy of the project with the specs, tests and sources left out.
- **Ask for more than one draft,** each from a different angle: a new user's first year, every promise in the docs, and what goes wrong.
- **Have the features placed twice,** by agents that can't see each other's answer. Where they disagree, an outcome is probably worded badly.
- **Have another one try to prove the list wrong,** by looking for outcomes that nobody would say, that overlap, or that are missing.
- **Check its numbers and its issue links yourself.** Those are the parts it gets wrong while sounding sure.

Then the owner reads the list of outcomes, before the page is written.

## Special cases

- **Several repos make one product,** such as a server and its apps. Each still gets its own page, about its own part: what the server does for the people who run it and the apps that call it, and what each app does for its user. Where an outcome also needs another repo, say so and link to that repo's page.
- **The project mostly serves your own other projects.** A few lines in the specs' README may be enough: who uses it, and what for.
- **There are only a few features.** Put the same list in the specs' README, and move it to a page once it gets long.

## A finished entry

This one is made up, for a photo app. It uses the optional *met when*, and shows a gap, a mismatch and an open question.

```markdown
## 3. I don't lose a photo

- **Features:** [deleting](Features/library/deleting.feature) and [importing](Features/library/importing.feature), though four of the nine scenarios in importing are unfinished.
- **Mismatch:** the guide says that a deleted photo [stays in the bin for 30 days](../Docs/guide.md#the-bin), and emptying the phone's storage [removes it sooner](https://github.com/example/photos/issues/12).
- **Gaps:**
  - an import that is [stopped halfway](../Docs/guide.md#importing) and started again.
- **Open question:** whether deleting an album [deletes its photos](https://github.com/example/photos/issues/15).
- **Met when:** no photo goes without the user asking for it. Not measured.
```

## Template

```markdown
# Desired outcomes

What people should be able to do with <project>, the features that serve each outcome, and what is missing. **<The one thing to know, such as which outcome has no features.>**

<Project> is for <who>. Each feature is listed once, under the outcome it mainly serves. A *gap* is something the docs promise that no scenario shows. The gaps were found by <how>, on <date>.

## What to work on next

The most serious first, as judged from this page on <date>. The order is a suggestion.

1. **<What goes wrong.>** <Who it hurts, and how.> *<Fix, decision, feature or docs>, <size and why>.* [Issue <n>](<link>), outcome <n>.

## 1. I can <what they want>

- **Features:** [<name>](Features/<folder>/<name>.feature).
- **Gaps:**
  - [<the promise>](../<doc>.md#<heading>).

## 2. <The next outcome>

- **Features:** none.
```
