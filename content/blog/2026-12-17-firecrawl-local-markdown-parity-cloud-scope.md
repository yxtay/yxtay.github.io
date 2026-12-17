---
title: "Firecrawl Local's markdown matches fastcrw on 50 URLs; search and blocked pages still leave the machine"
date: 2026-12-17
tags: ["firecrawl", "scraping", "self-hosting", "measurement"]
description: "On a 50-URL pass, firecrawl-local 0.1.1 and fastcrw 0.55.0 produced markdown of near-identical size and close boilerplate share. The difference is scope: local routes stop at scrape, map, crawl and batch scrape, while search, blocked pages and Alexandria go to Firecrawl Cloud."
---

On a 50-URL pass, `firecrawl-local` 0.1.1's markdown came out within noise of fastcrw 0.55.0 on size and boilerplate share. Extraction quality is not what decides between them. Scope is. Firecrawl's own docs say local routes stop at scrape, map, crawl and batch scrape: `/v2/search`, pages that refuse the machine and Alexandria data providers go to Firecrawl Cloud, crawl jobs live in memory and expire an hour after they start, and the advertised formats end at `markdown`, `html`, `rawHtml` and `links` (screenshots need Chrome). Calling Firecrawl Local "local" is true of the fetch and false of the product.

Checked against firecrawl-local 0.1.1 and fastcrw 0.55.0 on 2026-12-17.

## The 50-URL run: parity in aggregate, no winner per page

I sampled 50 URLs, one per host, from public pages cited in my research notes, and ran each through both backends once: markdown only, concurrency 3, 30-second per-request timeout, `FIRECRAWL_CLOUD=off` for the local pass. The corpus is [published as a list](/blog/firecrawl-local-50-urls.txt), every metric is in the [per-URL results table](/blog/firecrawl-local-50-urls-results.csv), and the [measurement script](/blog/firecrawl-local-50-urls-measure.py) is published with it. Local ran a build of the official crate (0.1.1) with its bundled Chromium; fastcrw was the stock 0.55.0 container with its Chrome and Lightpanda sidecars. The two passes ran one after the other, not interleaved.

| metric | firecrawl-local 0.1.1 | fastcrw 0.55.0 |
|---|---|---|
| pages returning non-empty markdown | 49/50 | 50/50 |
| median markdown characters | 12,258 | 12,079.5 |
| median line-boilerplate share | 40.36% | 37.82% |
| median word-set Jaccard (49 pairs) | — | 0.903 |
| median latency (sequential passes) | 879 ms | 731 ms |

The definition I used: **line-boilerplate share** is the share of non-empty lines that are link-only or image-only after stripping markdown links, images and tags, or that repeat elsewhere in the same document (normalised whitespace, appearing at least twice). **Jaccard** is over the lowercase alphanumeric word sets of the two outputs for the same URL.

The aggregate says "close"; the paired rows say "no consistent winner". The two markdown sizes were within 10% of each other on 20 of the 49 pages both fetched; local was more than 10% longer on 17 and more than 10% shorter on 12. Line-boilerplate share was within ±0.5 points on 14 pages; fastcrw was cleaner on 24 and local on 11. A 0.903 median Jaccard means the two extracted largely the same text in a different amount of chrome.

Local's own pipeline was mostly plain HTTP: 42 of its 49 successes were `local-fetch`, 6 used `local-browser`, and 1 was a PDF (`local-pdf`). Three URLs were flagged `blocked: true` on a Cloudflare 403 — the docs' definition of "pages that refuse your machine". With `FIRECRAWL_CLOUD=off`, local does not retry those through the cloud; fastcrw returned markdown for all 50, including those three. That is the cloud hand-off the next section describes, with no cloud to hand off to.

## Local routes are the contract

`firecrawl-local serve` answers exactly these paths, from the router in `serve.rs` at the 0.1.1 commit [lines 745-753](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/serve.rs#L745-L753):

| Route | Local? |
|---|---|
| `POST /v2/scrape`, `POST /v2/map` | yes |
| `POST /v2/crawl`, `GET`/`DELETE /v2/crawl/{id}` | yes |
| `POST /v2/batch/scrape`, `GET`/`DELETE /v2/batch/scrape/{id}` | yes |
| `GET /health` | yes |
| every other `/v2/*`, e.g. `/v2/search`, `/v2/parse` | forwarded to Firecrawl Cloud, unless `FIRECRAWL_CLOUD` says otherwise |
| `/v0/*`, `/v1/*` | not served |

The fallback is the router's `forward_handler`, and so any `/v2` path without a local handler is a cloud call ([serve.rs](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/serve.rs#L755)). `FIRECRAWL_CLOUD` has the modes the docs list, plus one behaviour the docs add in a sentence: an unrecognised value counts as `off`.

| `FIRECRAWL_CLOUD` | What it allows | Source |
|---|---|---|
| `auto` (default) | search, the blocked-page fallback, Alexandria | [docs](https://docs.firecrawl.dev/quickstarts/firecrawl-local#what-runs-where) |
| `search` | only `/v2/search` | [`cloud.rs` allows()](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/cloud.rs#L389-L398) |
| `off` | nothing; cloud-only paths return HTTP 501 `CLOUD_ONLY` | [`serve.rs` refusal](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/serve.rs#L209-L219) |

I confirmed the last row on the running 0.1.1 server: `POST /v2/search` with `FIRECRAWL_CLOUD=off` returned 501 with `"code": "CLOUD_ONLY"` and the message that the path runs on Firecrawl Cloud.

## What runs where, and what rides along

The quickstart's own table separates local work from cloud work:

| Feature | Where | Account |
|---|---|---|
| scraping, crawling, mapping, document parsing | machine | no |
| search | Firecrawl Cloud (there is no local index) | no; keyless search is rate limited |
| pages that refuse the machine (plain fetch and local browser both blocked) | Firecrawl Cloud fallback | no |
| Alexandria data providers (`find-tools`, `data`) | Firecrawl Cloud | free account |

Two details matter if you are replacing a self-hosted scraper. First, a cloud-fetched page comes back with `"source": "firecrawl-cloud"`; if the cloud cannot fetch it either, the document has `"blocked": true` and a warning ([docs](https://docs.firecrawl.dev/quickstarts/firecrawl-local#what-runs-where), [`cloud.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/cloud.rs#L650-L672)). Second, cloud calls carry a random install ID and the name of the tool that made them, which the docs say is how Firecrawl counts installs. In the 0.1.1 source that is the `x-firecrawl-install` header (a UUID persisted in an `install-id` file under the local home dir) and `x-firecrawl-harness` ([`cloud.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/cloud.rs#L72-L74), [header](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/cloud.rs#L433-L434), [harness](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/cloud.rs#L487-L490)). With `off`, neither leaves.

## Jobs die with the process; formats are narrowed

Crawl and batch jobs are stored in a `Mutex<HashMap>` in the serve process, with `const JOB_TTL: Duration = Duration::from_secs(60 * 60)` and expired jobs dropped whenever a job is created or looked up ([`serve.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/serve.rs#L37), [`drop_expired`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/serve.rs#L392-L405)). There is no queue or database: stop `serve` and every in-flight crawl is gone. The docs say the same in one line, and the code is why.

Formats are the other limit. The README and quickstart list `markdown`, `html`, `rawHtml` and `links`; screenshots need Chrome; local scrapes skip `json` and `summary` with a warning, and browser `actions` are ignored ([README @0.1.1](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/README.md), [limits](https://docs.firecrawl.dev/quickstarts/firecrawl-local#limits)). The 0.1.1 `Format` enum in `scrape.rs` has `Markdown`, `Html`, `RawHtml`, `Links` and `Screenshot`, which is why a screenshot request is not "unsupported format" but a conditional one ([`scrape.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/scrape.rs#L16-L34)).

## The image people find is a different server

The documented install is `cargo install firecrawl-local`, which needs Rust and a C compiler ([docs Install](https://docs.firecrawl.dev/quickstarts/firecrawl-local#install)). The `.github/workflows/publish-local.yml` at 0.1.1 runs on `apps/local/**` pushes, compares the crate version on `main` against crates.io, runs `cargo test`, and publishes the crate through crates.io trusted publishing in a `release` environment ([publish-local.yml](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/.github/workflows/publish-local.yml)). Its artifact is the `.crate` file; it builds no container image and attaches no binary release asset.

At write time crates.io had exactly two versions: 0.1.0 (2026-11-11) and 0.1.1 (2026-11-19) ([crates.io API](https://crates.io/api/v1/crates/firecrawl-local)). A container image tagged `ghcr.io/firecrawl/firecrawl` does exist, but it is built from `apps/api`, not `apps/local`: `deploy-image.yml` triggers on `apps/api/**` and resolves the image name through `resolve_api_image_version.py` ([deploy-image.yml](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/.github/workflows/deploy-image.yml), [script](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/.github/scripts/resolve_api_image_version.py)). The quickstart itself points self-hosters at the full server in `apps/api` "unchanged by Firecrawl Local" ([README](https://docs.firecrawl.dev/quickstarts/firecrawl-local#limits)). Running that image is the queues-and-workers product, not the one-binary Local.

For the other side of the comparison, fastcrw's own compatibility matrix declares its Firecrawl surface under `/firecrawl/v2/*` (verified end-to-end for scrape, search, extract, map, crawl and batch), keeps search on its own backend, and calls the root `/v2/*` a deprecated alias of the same handlers ([COMPATIBILITY-firecrawl.md](https://github.com/fastcrw/crw/blob/974887780f0653ec8a96f450eb79843088533d8d/COMPATIBILITY-firecrawl.md)). That is why the measurement above can call `/v2/scrape` on both.

## What to do with this

- If the scraper's job includes search, a crawl queue that outlives the process or the hour, `json`/`summary` extraction, browser actions, or the full server's every-format surface, Firecrawl Local alone is not a replacement. Keep the scraper you have, or self-host the full `apps/api` stack.
- If it only needs scrape, map, crawl, batch scrape, markdown/html/links on one machine, Local is a credible single binary — and on this run its markdown was as good as fastcrw's.
- If you accept the cloud hand-off, price it: search is keyless but rate-limited, blocked pages and Alexandria providers leave the machine, and cloud calls carry an install ID. Set `FIRECRAWL_CLOUD=off` and none of them leave the machine; `/v2/search` becomes a 501.
- Don't pick on markdown quality. Pick on which routes and state you need.

## Where this does not hold

- **One host, 50 URLs, one pass each, passes run sequentially — not interleaved or random-order.** The corpus is one URL per host from pages cited in my notes, not a random sample of the web; per-page wins split, so "within noise" is a statement about aggregates, not per-URL equality. Latencies come from sequential passes and are the weakest number in the table.
- **The renderer stacks differed.** Local used its bundled Chromium; fastcrw used its stock image plus Chrome and Lightpanda sidecars. Its 50/50 against local's 49/50 (including the three Cloudflare-blocked pages) may be a renderer-capability difference, not a fetching difference.
- **The cloud path was never called.** With `FIRECRAWL_CLOUD=auto` the three blocked pages (and search/Alexandria) would have gone to Firecrawl Cloud; I did not test that path, its rate limits, or the install-ID traffic. The hour-long job expiry is read from source, not waited out.
- **Only one PDF, no Office documents, no JS-rendering or anti-bot benchmark.** The docs say Office files parse locally; the corpus contained no Office file. `json`/`summary` skipping was not exercised either.
- **Versions are pinned and drift is likely.** This is 0.1.1 against 0.55.0, checked 2026-12-17; fastcrw had already released 0.56.3 by then, and a 0.1.x crate can change routes between posts.

## Sources

- [Firecrawl Local quickstart](https://docs.firecrawl.dev/quickstarts/firecrawl-local) — read 2026-12-17: the local/cloud split per route and command, the four named formats plus screenshots needing Chrome, in-memory crawl jobs with a one-hour expiry, `FIRECRAWL_CLOUD` modes, the `source`/`blocked` markers, and the random install ID plus tool name on cloud calls.
- [apps/local README at commit d339a063](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/README.md) — the 0.1.1 release README behind the docs page; routes, install requirements, limits, crate-only releases.
- [`serve.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/serve.rs) — router lines 745-753, cloud refusal lines 209-219, `JOB_TTL` line 37 and `drop_expired` lines 392-405.
- [`cloud.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/cloud.rs) — `allows()` modes, `source: firecrawl-cloud` and `blocked: true` insertion, install-id path and `x-firecrawl-install`/`x-firecrawl-harness` headers.
- [`scrape.rs`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/apps/local/src/scrape.rs) — the `Format` enum at lines 16-34.
- [crates.io API for firecrawl-local](https://crates.io/api/v1/crates/firecrawl-local) — exactly two versions, 2026-11-11 and 2026-11-19 (checked 2026-12-17).
- [`.github/workflows/publish-local.yml`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/.github/workflows/publish-local.yml) — crate-only publishing path, artifact, tests, trusted publish.
- [`deploy-image.yml`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/.github/workflows/deploy-image.yml) and [`resolve_api_image_version.py`](https://github.com/firecrawl/firecrawl/blob/d339a06385844136521b85b9300f0953da67a67a/.github/scripts/resolve_api_image_version.py) — which build `ghcr.io/firecrawl/firecrawl` from `apps/api`.
- [fastcrw COMPATIBILITY-firecrawl.md](https://github.com/fastcrw/crw/blob/974887780f0653ec8a96f450eb79843088533d8d/COMPATIBILITY-firecrawl.md) — its declared `/firecrawl/v2/*` surface, own search backend, `/v2/*` as a deprecated alias (doc updated 2026-08-16).
- Own measurement, 2026-12-17: [50-URL corpus](/blog/firecrawl-local-50-urls.txt), [per-URL results](/blog/firecrawl-local-50-urls-results.csv), method under "The 50-URL run".
