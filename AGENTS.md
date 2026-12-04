# AI Agent Instructions

Hugo + PaperMod personal blog. Project overview, setup, usage and post frontmatter: see
[README.md](README.md).

## Layout

| Path | Purpose |
|---|---|
| `config.yaml` | Site config (giscus, nav, search, social) |
| `content/blog/` | Posts; URLs are `/blog/<slug>/` and must not change |
| `content/{about,archives,search}.md` | Standalone pages; `archives`/`search` are layout stubs PaperMod requires |
| `layouts/_partials/` | Overrides for PaperMod: `comments.html` (giscus), `extend_head.html` (KaTeX) |
| `themes/PaperMod/` | Vendored upstream theme |

## Commands

```sh
hugo server   # dev server on :1313
hugo build    # build to public/ (gitignored)
```

## Conventions

- Never edit `themes/PaperMod/`. Customise by adding a same-named file under `layouts/`. Update the
  theme by copying upstream over it; `.pre-commit-config.yaml` excludes `themes/` for this reason.
- Keep the config named `config.yaml`: Vercel only auto-detects Hugo from `config.{yaml,toml,json}`
  containing `baseURL`.
- `HUGO_VERSION` (>= 0.158.0, PaperMod's minimum) lives in the **repository variable**
  `HUGO_VERSION` (Settings → Secrets and variables → Actions → Variables). The two GitHub
  workflows read it from there; do not hardcode it back into them.
  It is still duplicated in two places that cannot read repo variables, and those must be
  changed by hand alongside it: `vercel.json` (`build.env`, legacy but working) and the
  Cloudflare Pages build variable (dashboard, Production and Preview). Hosts' bundled Hugo
  is too old.
- KaTeX loads only on pages with `math: true`; giscus IDs are public and live in `config.yaml` (`params.giscus`); no env vars needed on any host.
- Commit via pre-commit hooks (gitleaks, actionlint, whitespace fixers).
