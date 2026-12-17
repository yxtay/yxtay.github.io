---
title: "Firecrawl Local's markdown matches fastcrw on 50 URLs; search and blocked pages still leave the machine"
date: 2026-12-17
tags: ["firecrawl", "scraping", "self-hosting", "measurement"]
description: "On a 50-URL pass firecrawl-local 0.1.1 and fastcrw 0.55.0 produced markdown of near-identical size and closeness on boilerplate share. The difference is scope: local routes stop at scrape, map, crawl and batch scrape, while search, blocked pages and Alexandria go to Firecrawl Cloud."
---

On a 50-URL pass, `firecrawl-local` 0.1.1's markdown came out within noise of fastcrw 0.55.0 on both size and boilerplate share. The fetch-and-clean itself is not the reason to pick one or skip one. The difference is scope, and Firecrawl's own documentation states it per route: scrape, map, crawl and batch scrape stay on the machine, while search, pages that refuse the machine and Alexandria data providers go to Firecrawl Cloud, crawl jobs live in memory for an hour, and formats stop at `markdown`, `html`, `rawHtml` and `links` (plus a screenshot when Chrome is present). Calling Firecrawl Local "local" is therefore true of the fetch and false of the product.

## The 50-URL run: parity in aggregate, no winner on individual pages

- State the corpus: 50 URLs, one per host, from public pages cited in my research notes; list and per-URL results linked.
- Give the headline numbers: 49/50 vs 50/50 success, median markdown chars 12,258 vs 12,080, median line-boilerplate share 40.4% vs 37.8%, median word-set Jaccard 0.903.
- State the nuance: boilerplate share within ±0.5 pt head-to-head gave fastcrw 24 wins, local 11, tie 14; size within ±10% for 20 of 49 pairs.

## Local routes are the contract

- List the local routes from `serve.rs`; every other `/v2` path falls through to cloud; v0/v1 not served.
- Explain the mechanism: fallback `forward_handler` + `FIRECRAWL_CLOUD` modes (`auto`, `search`, `off`; unrecognised = `off`).

## Search, blocked pages and Alexandria are cloud calls

- `FIRECRAWL_CLOUD=off` returns 501 `CLOUD_ONLY` for `/v2/search` — observed on the running 0.1.1 server.
- Blocked-page fallback: a page the local fetch and Chromium cannot load is fetched by the cloud, marked `"source": "firecrawl-cloud"`; if cloud fails `"blocked": true` with a warning. Measured: 3 of 50 URLs were flagged blocked by local with cloud off.
- Telemetry: cloud calls carry a random install ID (`x-firecrawl-install`, persisted on disk) and the tool name (`x-firecrawl-harness`).

## Crawl and batch jobs live in memory and expire after an hour

- `JOB_TTL` is 60 * 60 seconds; the job store is a `Mutex<HashMap>` in the process; jobs are dropped on lookup once expired; a restart loses them.

## The published artifact is a crate; the image is a different server

- `publish-local.yml` only packages and publishes the crate to crates.io; requires Rust and a C compiler; crates.io has exactly 0.1.0 (2026-11-11) and 0.1.1 (2026-11-19).
- `ghcr.io/firecrawl/firecrawl` is built from `apps/api` by `deploy-image.yml` — the full server with queues, workers and every format; not this binary.
- fastcrw's own compatibility matrix declares Firecrawl v2 compatibility under `/firecrawl/*` and keeps search on its own backend.

## Decision rule

- If the scraper needs search, a persistent crawl queue, json/summary formats or Office parsing, Firecrawl Local alone does not replace a self-hosted server; keep the existing scraper or the full `apps/api` stack.
- If it only needs ephemeral scrape/map/crawl, Local is a viable single binary, but price the cloud hand-off and the crate-only install before migrating.

## Where this does not hold

- Limits list: one host, 50 URLs, one pass each, different renderer setups (local: bundled Chromium; fastcrw: stock image with Chrome and Lightpanda sidecars), unpaired ordering, no cloud-on path tested, no JS/anti-bot benchmark, versions pinned to 0.1.1 and 0.55.0 on 2026-12-17.

## Sources

- Firecrawl Local quickstart docs
- apps/local README at commit d339a063 (0.1.1)
- serve.rs, cloud.rs, scrape.rs at same commit
- crates.io firecrawl-local API
- publish-local.yml and deploy-image.yml / resolve_api_image_version.py at pinned commits
- fastcrw COMPATIBILITY-firecrawl.md at commit 974887780
- own measurement artifacts
