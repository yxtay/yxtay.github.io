# AI Agent Instructions

Hugo + PaperMod personal blog. Project overview, setup, usage and post frontmatter: see
[README.md](README.md).

## Layout

| Path | Purpose |
|---|---|
| `config.yaml` | Site config (giscus, nav, search, social) |
| `content/blog/` | Posts; the file path is the URL (`/blog/<YYYY-MM-DD>-<slug>/`) |
| `content/{about,archives,search}.md` | Standalone pages; `archives`/`search` are layout stubs PaperMod requires |
| `layouts/_partials/` | Overrides for PaperMod: `comments.html` (giscus), `extend_head.html` (KaTeX) |
| `themes/PaperMod/` | Vendored upstream theme |
| `templates/` | Starting points: `post.md` |
| `CONTRIBUTING.md` | The writing standard: topic card → draft → PR, and what counts as evidence |
| `.github/ISSUE_TEMPLATE/topic.md` | Blog topic card (markdown issue template, so `gh issue create --template "Blog topic"` works) |
| `.github/PULL_REQUEST_TEMPLATE.md` | Default PR body (non-post changes) |
| `.github/PULL_REQUEST_TEMPLATE/post.md` | Post PR body: evidence table, unverified list, checklist; use `gh pr create --template .github/PULL_REQUEST_TEMPLATE/post.md` |

## Commands

```sh
hugo server   # dev server on :1313
hugo build    # build to public/ (gitignored)
```

`pages.yml` builds on every PR and pushes that build as the `site-preview` artifact —
nothing is published from a PR. Only a push to `main` uploads the Pages artifact and
deploys.

## Writing

Posts are technical software and AI engineering: mechanisms, defaults, cost, failure
modes — the things a practitioner can act on. The full standard is
[CONTRIBUTING.md](CONTRIBUTING.md); these are the parts an agent must not violate.

- **Every factual claim traces to a public primary source.** Source code, release notes,
  commit/issue threads, specs, vendor docs, or a reproducible measurement with its method.
  Not a blog post about the source, not a generated summary, not a forum reply.
- **A private source is not a citation.** Chat transcripts, private repos, internal
  hostnames, customer data and homelab state are a hint about what to look up. If a claim
  only exists privately, reproduce it publicly (script + output) or drop it.
- **Verify at write time, and name the version.** Defaults, limits, prices and versions
  drift; a citation is the page or line actually read.
- **Never invent** a measurement, a source's behaviour, a quote, or an issue.
- **No secrets or private identifiers** — credentials, tokens, internal IPs/hostnames,
  customer names, private URLs. Pre-commit runs `gitleaks` as a backstop, not as the rule.
- **Post frontmatter is `title`, `date`, `tags`, `description`** (+ `math: true` for
  KaTeX). Posts are written with no `draft: true`: a draft is excluded from the build, so
  the CI check would validate nothing. The PR is the draft; merging publishes.

## Conventions

- Never edit `themes/PaperMod/`. Customise by adding a same-named file under `layouts/`; the theme
  is a verbatim copy of upstream and `.pre-commit-config.yaml` excludes `themes/` for this reason.
  `theme-sync.yml` replaces it with upstream `master` weekly and opens a PR when it differs.
- Keep the config named `config.yaml`: Vercel only auto-detects Hugo from `config.{yaml,toml,json}`
  containing `baseURL`.
- `HUGO_VERSION` (>= 0.158.0, PaperMod's minimum) is set per host, because no host can read
  another's config. Nothing in this repo hardcodes it:
  - GitHub Actions: the **repository variable** `HUGO_VERSION` (Settings → Secrets and
    variables → Actions → Variables). Both workflows read it.
  - Vercel: the project's **Environment Variables** settings (dashboard).
  - Cloudflare Pages: the build variable (dashboard, Production and Preview).
  Hosts' bundled Hugo is too old, so each of the three must be bumped by hand together.
- KaTeX loads only on pages with `math: true`; giscus IDs are public and live in `config.yaml` (`params.giscus`); no env vars needed on any host.
- Commit via pre-commit hooks (gitleaks, actionlint, whitespace fixers).
