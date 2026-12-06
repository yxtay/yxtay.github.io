# Writing a post

Two stages, and the split is deliberate: **a topic is agreed before research time is
spent, and a draft is agreed before it is published.** Reviewing a 200-word topic card is
cheap; reviewing a 2,000-word draft is not. Reject early, not late.

```
topic card (issue)  ->  approved  ->  draft (branch)  ->  PR  ->  merge = publish
```

## Stage 1 — topic card

Open a *Blog topic* issue (`.github/ISSUE_TEMPLATE/topic.md`). The card must state a
**thesis**, not a subject: "SQLite's WAL reset race" is a subject, "a WAL reset race made
corruption look like failing hardware, and the fix is a version pin" is a thesis.

The maintainer approves a card when the required sections are filled and the thesis is
falsifiable, and labels the issue `topic/approved`. A rejected card is closed with the reason — the reason
is the useful artifact, because it stops the same idea being re-proposed in a month.

Do not open a card you cannot source in public. See **Evidence**.

## Stage 2 — draft

```sh
git checkout -b feat/<slug>
cp templates/post.md content/blog/<YYYY-MM-DD>-<slug>.md
hugo server            # http://localhost:1313/blog/<YYYY-MM-DD>-<slug>/
git commit -m "feat: add post <title>"
git push -u origin feat/<slug>
gh pr create --template .github/PULL_REQUEST_TEMPLATE/post.md
```

The PR body is `.github/PULL_REQUEST_TEMPLATE/post.md`; open the PR once every item in its
checklist is ticked. CI builds the site, and the Vercel bot comments a preview link on the
PR — that is the reviewable object.

### Filename and URL

`content/blog/<YYYY-MM-DD>-<slug>.md` — the path is the URL, `/blog/<YYYY-MM-DD>-<slug>/`.
The slug is lowercase kebab-case and the date is the publication date: today or earlier,
because Hugo leaves a future-dated post out of the build and the preview. Merging publishes
immediately.

URL stability is a **preference, not a constraint**: this is a low-traffic blog, so breaking
a URL is acceptable when the new one is better. If an inbound link is worth preserving, keep the old
path with `url: /blog/<old-slug>/` in frontmatter instead of freezing a bad filename.

### Frontmatter

See `templates/post.md`. The title is a concrete claim, not a subject. `draft: true` is **not** used for PR
drafts — a draft is excluded from the build, so the preview would show nothing.
The PR is the draft; merging is publishing.

## Evidence

**Every factual claim traces to a public primary source.** This is a structural rule, not
a style preference.

- **Primary beats secondary.** Source code, release notes, commit and issue threads, specs,
  vendor docs, a reproducible measurement with its method. Not a blog post *about* the
  source, not an AI summary, not a forum reply.
- **Private sources are not evidence.** Chat transcripts, private repos, internal hostnames,
  customer data, and your own homelab state are a hint about what to go look up, never a
  citation. If a claim only exists in a private system, either reproduce it publicly
  (a script in the PR, run output pasted with the command that produced it) or drop the claim.
- **Verify at write time.** Docs move. A version number, a default, a price, a limit —
  re-check it in the same session that writes it, and say which version you checked.
- **Date the post's facts.** Posts are not routinely revisited, so each must stand on its own: state
  the version and the date checked in the post (e.g. "Checked against X 1.2.3, 2026-12-05").
- **Mark the boundary.** "I measured X on Y, N=…" is honest. "X is faster" is a claim
  about the world. Say which one you are making.
- **Cite the thing you read.** Link the exact page, section, or line. A repo root link is
  not a citation.
- **Pin the link.** Source code: a commit-SHA permalink, not `main`. Docs: the versioned
  URL, not `latest`. A link that can change under the claim is not a citation.

A section is not a citation. If a paragraph has no source and is not your own stated
reasoning, it does not ship. A claim stronger than its source is a factual error; a right
but unsourced claim is an assertion the reader cannot check.

## Shape

Technical software and AI engineering. Working constraints, cost, failure modes, the
mechanism behind a default — things a practitioner can act on.

- **Argue one thing.** One mechanism, one decision, or one measurement per post. If it
  needs "and also", it is two posts.
- **Open with the finding.** Not with "in today's fast-moving landscape". The first
  paragraph states the claim; the rest earns it.
- **Show the mechanism.** The reader came for *why*, and a mechanism is what makes the
  post true rather than plausible. Traces, source excerpts, tables, diffs.
- **State the limits.** Sample size, versions, hardware, what you did not test. The
  limits section is what separates a measurement from marketing.
- **No survey without a verdict.** A comparison ends with a pick and the criterion that
  decided it, or it is a link list.
- **Code is runnable.** Every snippet either runs as shown or is marked `# elided`.
- **Under 2,000 words, and shorter is preferred.** Length is not depth. Over 2,000 is a
  signal to cut, not to add a section; if a post lands well under it, leave it there.

## Hard limits

- State only what you read or ran, and cite only pages you opened at the version you
  checked. Mark inference as inference. Never invent a measurement, a source's behaviour,
  a quote or an issue.
- AI drafting help is fine; the author owns every claim, verifies it against its source,
  and runs any code or measurement shown as run.
- Write public information only: no secrets, credentials, tokens, private keys, internal IPs
  or hostnames, customer names, private URLs, or non-public work material even if it is not
  a secret. Pre-commit runs `gitleaks`; it is a backstop, not the rule.
- Evidence is a public source, never a conversation transcript or personal data.
- Never push to `main`. Merge only through a PR, after walking its checklist; there is one
  maintainer, so the checklist and the preview are the review.

## Commit and branch

Branch `feat/<slug>` for a post (optionally `feat/<slug>-<part>` for a series) and
`fix/<slug>` for a correction, which arrives as a *Post correction* issue and is fixed in
place. Conventional Commits: a new post is `feat:`, a correction `fix:`, plus `ci:`, `docs:`. Pre-commit runs on every commit (whitespace, gitleaks,
actionlint) and should stay clean rather than be skipped.
