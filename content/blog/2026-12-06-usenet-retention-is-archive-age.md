---
title: "A Usenet retention figure is the age of the archive, not the share of it that survives"
date: 2026-12-06
tags: ["usenet", "nntp", "measurement", "data-loss"]
description: "A provider's advertised retention is a clock: Eweka's headline number advanced exactly 1.00 day per day for 13 months, and past a point it stops moving. Measured availability at that age is 43% for one provider and 99.9% for another."
---

Every Usenet provider sells retention in days. The number reads like a coverage rate — "6,683 days" sounds like the archive goes back that far and is mostly there — but it is only the age of the oldest article the provider intends to keep. Two providers can advertise nearly the same number and deliver 43% versus 99.9% at that age, and four of ten advertised ages they measurably stopped honouring at **90 days**.

Nothing here is a provider recommendation. It is what the two public measurements of retention agree and disagree on, and what that means for anyone building an availability check.

## The advertised number is a clock

The strongest evidence is not in either run. Eweka's headline number, sampled from Wayback captures:

| Captured | Advertised | Implied oldest post date |
|---|---|---|
| 2025-10-05 | 6,257 days | 2008-08-18 |
| 2026-01-02 | 6,346 days | 2008-08-18 |
| 2026-04-07 | 6,440 days | 2008-08-19 |
| 2026-07-13 | 6,538 days | 2008-08-18 |
| 2026-10-06 | 6,623 days | 2008-08-18 |
| 2026-12-06 (live) | 6,683 days | 2008-08-19 |

The advertised number advanced **410 days across a 410-day span** — 1.00 day per day — and the date it points at never moved. The same shape holds back to 2016 (2,765 → 3,183 → 4,161 → … → 6,346, rate 0.994 days/day over 3,561 days), and for Newshosting (6,529 → 6,678 across 149 days, rate 1.00).

That is the definition of an age, not a rate. "6,683 days" is arithmetic on a fixed epoch, not a claim that 6,683 days of posts are retrievable. A retention figure that increments daily carries no information about what is still there, because it would read the same if the provider lost half its archive overnight.

## What is actually there at the advertised age

The [July 2026 rexum run](https://usenet.rexum.space/blog/usenet-retention-tests-july-2026) is the measurement: ~78,000 real NZBs spanning August 2008 → July 2026, up to 100 sampled segments each, probed against ten providers over 22 days, ~73.1M segment checks, ~33 TiB transferred. Each provider's advertised age is compared against the 90-day bucket spanning it:

| Provider | Advertised | Measured at that age |
|---|---|---|
| Eweka | 6,607 d | **99.9%** |
| Newshosting | 6,610+ d | **99.9%** |
| PureUsenet | 4,100 d | 99.1% |
| TweakNews | 5,000 d | 85.3% |
| UsenetExpress | 4,000 d | 80.6% |
| EasyUsenet | 4,000+ d | 69.6% |
| ViperNews | 4,500+ d | 59.6% |
| Giganews | ~1,825 d | 54.7% |
| **Blocknews** | **~5,500 d** | **43.2%** |
| Usenet.Farm | no binary age | 7.4% at 3,000 d |

Same claim shape, a 56-point spread in outcome. The number that answers a downloader's question is the run's 95% horizon — the end of the last 90-day bucket at or above 95% availability, with one grace bucket:

| Provider | 95% horizon |
|---|---|
| Eweka, Newshosting | 6,570 d (the sample limit) |
| PureUsenet | 4,140 d |
| TweakNews | 4,050 d |
| EasyUsenet | 990 d |
| **Blocknews** | **450 d** |
| Giganews, UsenetExpress, ViperNews | 90 d |
| Usenet.Farm | 0 d |

Four providers fall off a cliff within one day past ~90 days and sit at 20–35% for the rest of the first year. None of them advertise that, and one of them advertises "over 5 years of binaries" while holding 54.7% at that age.

**The 450 days is not "usable to 450 days".** It is the end of the last bucket that cleared a threshold *this run* chose, on *this sample*. The run says so itself, and a second measurement disagrees enough to prove the point.

## The second measurement disagrees, and that is the finding

[NZB Checker's retention comparison](https://nzbchecker.com/retention) is an independent, continuously updated run — 49,346 NZBs, seven backbones, updated 2026-12-06. It uses the same command class (NNTP `BODY`, body transferred and checked for completeness) and the same unavailable codes (430, 451). Its numbers for the same backbones and the same age band:

| Provider | rexum, day 365 | NZB Checker, 0–1 year |
|---|---|---|
| Giganews | 21.50% | **61.0%** |
| UsenetExpress | 37.38% | 64.6% |
| Netnews (Blocknews) | not stated at that age | **61.6%** |

Both are careful runs, and Giganews differs by **40 points** at the same age. Netnews, which rexum puts at a 450-day horizon, reads 61.6% for the newest year and 43.8% for 12–13-year-old posts in NZB Checker.

The honest conclusion is not that one is wrong. It is that "availability at age X" is a property of *a sample and a rule*, not of a provider, and a number quoted without its sample is not checkable. The corpora differ (rexum: ~12 NZBs/calendar-day, time-balanced across 18 years; NZB Checker: scanned by year and genre at a few sources), as do segment sampling and retry handling. That disagreement is the strongest argument for the thesis, so it belongs here rather than in a footnote.

What both agree on is structural: Omicron holds ~95–100% across ages, and a group of providers holds far less than they advertise.

## Why the method decides the number

A retention probe can silently measure the wrong object. RFC 3977 §6.2 says the four article commands "are very similar. They differ only in the parts of the article that are presented to the client and in the successful response code." §6.2.2 defines `HEAD` as "behaves identically to the `ARTICLE` command except that … only the headers are presented", and §6.2.4 defines `STAT` as the same "except that … it is NOT presented to the client and the response code is 223 instead of 220."

So `STAT` and `HEAD` answer *"does the server know this Message-ID"*; `ARTICLE` and `BODY` answer *"can it still hand me the bytes"*. Providers keep the header/index database separate from the spool, so the index entry outlives the article — and a health check built on `STAT` can read near 100% on an archive that is mostly gone. Both measurement runs probe the body for this reason; NZB Checker notes it switched to `BODY` after `STAT` flattered providers in its first version.

The order of magnitude is not subtle. A separate 14M-NZB sweep re-tested 528,000 releases that looked dead everywhere: `STAT` reported about 107,000 as recovered, and of a small downloaded sample only **3–4%** still had a body. A 70,000-article sample that `STAT` read as available yielded about **1%** that would download.

Two more choices move the answer as much as the provider does:

- **Retry policy.** rexum retries a broken transfer up to three times and *excludes* it from the retention calculation rather than counting it as a loss. NZB Checker retries once, leaves it out, and drops a backbone's result entirely if more than half its requests fail. Both are reasonable; both mean a bad network day looks like neither success nor failure.
- **Time-balancing.** rexum samples ~12 NZBs per calendar day so 2026's upload volume does not swamp 2010's. A corpus sampled by popularity instead would report much higher availability, because recent posts are near 100% everywhere.

## What to do with this

1. **Read the horizon, not the headline.** Ask which age the provider still clears your loss tolerance at. If you only download recent posts, retention barely matters and price should decide; if you download years-old posts, the measured horizon is the only number that means anything.
2. **Never quote an availability percentage without its sample.** Include NZBs checked, sample rule, command, date. The Giganews 21.50-vs-61.0 gap is what happens when you do not.
3. **If you build an availability check, probe the body.** `STAT` and `HEAD` are cheaper and will report a healthier archive than you have. That is not a tuning detail; it inverts the answer.
4. **A second account is worth it only if it fails differently.** In the 1–5 year band, 97% of the segments Eweka could not deliver were also missing from Newshosting, PureUsenet and TweakNews — all Omicron. An Omicron sibling moved coverage by at most **0.04 points**; a weaker service from outside the group moved it **1.6 to 2.7**. Eweka + Blocknews was the best pairing in every band.

## Where this does not hold

- **These are segment-retention probabilities, not completion rates.** PAR2 repair is not modelled by either run. Every percentage means "chance this article body comes back", never "chance my download finishes". NZB Checker's Complete/Repairable/Incomplete status estimates repairability from parity counts, which is still an estimate.
- **Neither is your archive.** Both sample a corpus — rexum ~12 NZBs/day, NZB Checker by year and genre at a few sources — so both reflect what those sources carry. Your indexer, group mix, content type and download age distribution will differ.
- **The advertised figures are dated snapshots and they move.** They advance about a day per day, so a quoted number is stale within a week. Live 2026-12-06: Eweka 6,683 d, Newshosting 6,687+ d, UsenetExpress "many articles over 6,000 days old" — up from 4,000 d on 2026-10-30, a 2,000-day jump in five weeks, from a provider whose measured 95% horizon is 90 days.
- **The non-monotonic shape is unexplained.** Giganews measures 21.50% at day 365 but 54.7% at 1,825 days; UsenetExpress 37.38% at day 365 but 80.6% at 4,000. rexum declines to give a mechanism — selective survival, era-concentrated takedowns and sample composition cannot be separated from its data. Do not extrapolate the cliff downward.
- **The Blocknews ~5,500-day figure is not a provider page.** rexum sources it to a community discussion, `blocknews.net` did not answer (HTTP 500) when checked, and the almanac records "Retention, claimed 5,500 days". Quote it as a widely repeated claim, not vendor marketing.
- **The advertised-vs-measured table mixes dates.** Those measurements are July 2026; the claims beside them were captured 2026-09-20. The Omicron horizons use the sample's own limit (the corpus starts August 2008), so 6,570 days is a floor, not proof that nothing older is held.

## Sources

- [rexum, "Usenet Retention Tests July 2026"](https://usenet.rexum.space/blog/usenet-retention-tests-july-2026), published 2026-09-27, read 2026-12-06 — the ~78,000-NZB run, the advertised-vs-measured table, the 95% horizons, the 97%-shared-misses pairing table, and the caveat that the horizons are "produced by this test's rule and sample, not provider-advertised retention limits". Its claim column (Eweka 6,607 d, Newshosting 6,610+ d) was captured 2026-09-20.
- [RFC 3977 §6.2](https://www.rfc-editor.org/rfc/rfc3977) — the four commands "differ only in the parts of the article that are presented"; `HEAD` (§6.2.2) and `STAT` (§6.2.4) are defined as ARTICLE minus the body.
- [NZB Checker, "Usenet Retention Comparison 2026"](https://nzbchecker.com/retention), updated 2026-12-06 — 49,346 NZBs, seven backbones; Giganews 61.0% and Netnews 61.6% at 0–1 year. Its [method page](https://nzbchecker.com/how-it-works), reviewed 2026-10-23 — `BODY` sampling, the 430/451 codes, "why BODY and not STAT", and the limitations list.
- [Eweka](https://www.eweka.nl/en) — live 6,683 days on 2026-12-06; Wayback captures 2025-10-05 → 2026-11-19 for the increment series (6,257 → 6,667). Same method for [Newshosting](https://www.newshosting.com/) (6,529 → 6,678 in 149 days, live 6,687+) and [UsenetExpress](https://www.usenetexpress.com/) (6,000 d on 2026-12-03, 4,000 d on 2026-10-30).
- [Usenet Almanac: Blocknews](https://usenetalmanac.com/provider/blocknews/) — "Retention, claimed 5,500 days"; [backbones guide](https://usenetalmanac.com/guides/backbones/) — sixty-eight brands, ten networks.
- [r/usenet, "A rant on provider retention and NZB health checking"](https://www.reddit.com/r/usenet/comments/1xxpr05/a_rant_on_provider_retention_and_nzb_health/) — a different operator's 14M-NZB sweep: `STAT`-present/`BODY`-430, 528,000 rechecked where `STAT` claimed ~107,000 recovered and ~3–4% kept a body, the 70,000-article sample that yielded ~1% downloadable, pools-offline-for-maintenance, and the 5.6% failure floor. Not affiliated with rexum.

Page reads and Wayback captures 2026-12-06; measured values quoted as published, not re-executed.
