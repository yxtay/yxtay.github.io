---
title: "Concrete claim, not a subject area"
date: 2026-01-01
tags: ["tag-one", "tag-two"]
description: "One sentence: the claim, used for listings and social cards."
# math: true    # uncomment to load KaTeX on this page only
---

<!--
HOW TO USE THIS TEMPLATE
- Copy to content/blog/<YYYY-MM-DD>-<slug>.md and fill the sections in order.
- Not every section applies. Delete a section rather than leaving it empty.
- DELETE ALL HTML COMMENTS BEFORE REQUESTING REVIEW, including this one.
- Hard rule: every factual claim traces to a public primary source. Your own reasoning
  is fine, but it must read as reasoning ("this implies", "because of X at line Y"),
  not as a reported fact.
-->

<!-- OPEN: 2-4 sentences. State the finding. A reader who stops here should have
something true and useful. No scene-setting, no "in today's landscape". -->

## The problem as it actually presents

<!-- The reader's situation before the mechanism is known: the symptom, and why the
obvious explanation is wrong or incomplete. This is what makes the post worth reading
instead of a docs restatement. -->

## What is really happening

<!-- The mechanism. This is the load-bearing section.
- Cite the specific thing you read: a line of source, a commit, a release note, a spec.
- Show the smallest artifact that proves it: a trace, a diff, an excerpt, a table.
- If you inferred it rather than read it, say which. -->

```sh
# runnable, or marked: # elided
```

## How to tell it apart

<!-- The discriminating test. What does a practitioner run to know which case they are in?
   Give the command, the expected output for each case, and what it means. -->

| Observation | Means |
|---|---|
| | |

## What to do

<!-- The decision, with its cost. Not "be careful" — the actual change, and what it
   costs in money, latency, complexity, or lock-in. -->

## Where this does not hold

<!-- Limits, honestly: versions not tested, workloads not covered, sample size, hardware,
   what would change the conclusion. This section is what makes the rest trustworthy;
   it is not a disclaimer to be minimised. -->

## Sources

<!-- Public, primary, specific. One line each, with what it supports.
     Prefer: source code lines, release notes, specs, commit/issue threads, vendor docs,
     your own reproducible measurement with its method.
     Not: chat transcripts, private repos, internal hosts, secondary blog posts,
     AI-generated summaries, or a bare repo root link. -->

- [Title](https://example.com/exact/page#section) — what it supports

<!--
BEFORE YOU OPEN THE PR
- [ ] One argument, and the post makes it
- [ ] Every claim in the Evidence table of the PR body has a public source here
- [ ] Versions and the date checked stated in the post for anything that drifts; links pinned (commit SHA, versioned docs)
- [ ] Code runs as shown, or is marked `# elided`
- [ ] No comments left in the file; no placeholder text
- [ ] Filename date matches `date:`; no existing post renamed
-->
