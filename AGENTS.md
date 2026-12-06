# AI Agent Instructions

Hugo + PaperMod personal blog. Overview, setup, KaTeX and giscus: see
[README.md](README.md).

```sh
hugo server   # dev server on :1313
hugo build    # build to public/ (gitignored)
./build.sh    # build the way each host builds (see Conventions: baseURL)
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
- `baseURL` in `config.yaml` is the production domain (`https://yxtay.github.io/`). Every absolute
  URL in the output — `rel=canonical`, `og:url`, `sitemap.xml`, RSS `<link>`/`<guid>`, share
  buttons — is built from it, so a preview built with it links back to production. All hosts
  therefore build through **`./build.sh`** (Build Command on Vercel and Cloudflare, same command in
  `pages.yml`), which overrides the base URL only where the host serves a different domain:
  - Cloudflare Pages previews: `$CF_PAGES_URL` (full URL with scheme, always `*.pages.dev` — never
    the custom domain, so the production branch must not use it).
  - Vercel previews: `$VERCEL_BRANCH_URL`, else `$VERCEL_URL` (host only, no scheme).
  - Production branches, GitHub Actions and local builds: `config.yaml` as-is.
  - `HUGO_BASEURL` overrides everything (Hugo's own variable; a `-b` flag beats it).
  Do not enable `relativeURLs`: it rewrites `href`/`src` after rendering but leaves `canonical`,
  `og:url`, the sitemap and RSS absolute, so it neither fixes previews nor changes SEO metadata.
- `pages.yml` builds every PR to `main` and publishes nothing from it; the Vercel bot comments the
  preview link. Only a push to `main` deploys.
- Commit through the pre-commit hooks. `gitleaks` is the backstop for secrets, not the rule.
