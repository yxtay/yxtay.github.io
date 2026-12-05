# AI Agent Instructions

Hugo + PaperMod personal blog. Overview, setup, KaTeX and giscus: see
[README.md](README.md).

```sh
hugo server   # dev server on :1313
hugo build    # build to public/ (gitignored)
```

Before creating or editing anything under `content/blog/`, or a topic card, read
[CONTRIBUTING.md](CONTRIBUTING.md). A claim ships only with a public primary source: state
what you read or ran, mark inference as inference, and write public information only.

## Layout

| Path | Purpose |
|---|---|
| `content/blog/` | Posts; the file path is the URL (`/blog/<YYYY-MM-DD>-<slug>/`) |
| `content/{archives,search}.md` | Layout stubs PaperMod requires |
| `layouts/_partials/` | Overrides for PaperMod: `comments.html` (giscus), `extend_head.html` (KaTeX) |
| `themes/PaperMod/` | Vendored upstream theme |

`templates/post.md` defines post frontmatter and structure.

## Conventions

- Customise the theme by adding a same-named file under `layouts/`, never by editing
  `themes/PaperMod/`: it is a verbatim copy of upstream, and `.pre-commit-config.yaml`
  excludes `themes/` for this reason. `theme-sync.yml` replaces it with upstream `master`
  weekly and opens a PR when it differs.
- Keep the config named `config.yaml`: Vercel only auto-detects Hugo from `config.{yaml,toml,json}`
  containing `baseURL`.
- `HUGO_VERSION` (>= PaperMod's minimum, see README) is set per host, because no host can
  read another's config. Nothing in this repo hardcodes it:
  - GitHub Actions: the **repository variable** `HUGO_VERSION` (Settings → Secrets and
    variables → Actions → Variables). Both workflows read it.
  - Vercel: the project's **Environment Variables** settings (dashboard).
  - Cloudflare Pages: the build variable (dashboard, Production and Preview).
  Hosts' bundled Hugo is too old, so each of the three must be bumped by hand together.
- `pages.yml` builds every PR to `main` and publishes nothing from it; the Vercel bot comments the
  preview link. Only a push to `main` deploys.
- Commit through the pre-commit hooks. `gitleaks` is the backstop for secrets, not the rule.
