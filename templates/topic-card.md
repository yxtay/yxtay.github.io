# [topic] <concrete claim, not a subject area>   <- the issue title IS the working title

> Markdown mirror of `.github/ISSUE_TEMPLATE/topic.yml`, for creating a card with
> `gh issue create --body-file templates/topic-card.md`. The form is the source of truth
> for the fields; keep this file in step with it.

**Thesis (what the post argues).**
Two or three sentences. A claim a knowledgeable reader could disagree with, plus the
mechanism behind it.

**Why this is worth writing.**
What makes it more than a restatement of the docs: a measurement, a failure you diagnosed,
a contradiction between sources, a decision with a cost.

**Audience.** Who should read it, and what should they be able to do afterwards?

**Primary sources (3–6).** Public, primary, specific — source code, release notes,
commit/issue threads, specs, vendor docs, or a reproducible measurement with its method.
One per line with what it supports.
- https://… — what it supports

**What is hard, uncertain, or unverifiable.**
Name the weakest link now. If the core claim cannot be verified from public sources, say
so — that is how a card gets rejected cheaply instead of after a rewrite.

**Scope and non-goals.** What this post will not cover.

**Effort.** small (≤1 day) / medium (2–3 days) / large (1 week+).

**Shape.** diagnosis / comparison / deep dive / measurement / field note.

**Attestations.**
- [ ] Every claim traces to a public source; nothing depends on a private conversation,
      private repo, or internal host state.
- [ ] No secret, credential, internal hostname, IP, customer identifier, or private URL.
- [ ] Primary sources are reachable without an account, or a public alternative exists.
- [ ] Not a restatement of an existing post here or of the linked docs' own summary.
