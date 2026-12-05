---
name: Blog topic
about: Propose a technically grounded post. Only approved topics become drafts.
title: "[topic] "
labels: topic/idea
---

<!--
A topic card is a contract for a post: a reader should be able to tell, from this card
alone, what the post will claim and what evidence it will stand on. The issue title is the
working title — a concrete claim, not a bare technology name and not "Thoughts on X".

Rules that void a card:
- No private sources. Chat transcripts, private repos, internal host state and customer
  data are not evidence; at most they are a hint about what to look up.
- A topic is not an angle. "SQLite WAL mode" is a topic. "WAL's reset race made corruption
  look like disk failure; the fix is a version pin" is an angle.

Create from the CLI: gh issue create --template "Blog topic" --title "[topic] <claim>"
-->

## Thesis

<!-- 2-3 sentences. A claim a knowledgeable reader could disagree with, plus the mechanism
and why it is more than a restatement of the docs (a measurement, a diagnosed failure, a
contradiction between sources, a decision with a cost). -->

## Primary sources

<!-- 3-6, public and specific: source code, release notes, commit/issue threads, specs,
vendor docs, or your own reproducible measurement with its method. One per line, with
what it supports. Reachable without an account.
- https://... — what it supports -->

## Weakest link

<!-- What is hard, uncertain or unverifiable. If the core claim cannot be verified from
public sources, say so — that is how a card is rejected cheaply instead of after a rewrite. -->

## Scope and non-goals

<!-- What the post will not cover. -->

## Outline (optional)

<!-- 5-8 bullets, claim first. -->

## Audience, effort, shape (optional)

<!-- Who reads it and what they can do afterwards. Effort: small (<=1 day) / medium (2-3 days) /
large (1 week+). Shape: diagnosis / comparison / deep dive / measurement / field note. -->

- [ ] Every claim traces to a public source; no secret, internal hostname/IP, customer
      identifier or private URL appears here or will appear in the post.
