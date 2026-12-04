# yxtay.github.io

Personal blog: thoughts on applied data science and machine learning engineering.

Built with [Hugo](https://gohugo.io/) and the [PaperMod](https://github.com/adityatelange/hugo-PaperMod) theme, deployed to GitHub Pages.

## Requirements

- Hugo >= 0.158.0

The theme is vendored in `themes/PaperMod`, so no `git submodule` or Go toolchain is needed.

## Usage

```bash
hugo server      # http://localhost:1313
hugo build       # output in public/
```

## Writing

Posts live in `content/blog/`:

```yaml
---
title: "Post title"
date: 2020-06-30
tags: ["python"]
description: "One-line summary used for listings and social cards."
---
```

Set `math: true` in a post's frontmatter to load KaTeX on that page.

## Comments

Comments use [giscus](https://giscus.app/). The widget renders nothing until `repo` and `repoId`
are set. IDs come from environment variables, not `config.yaml`:

| Variable | giscus value |
|---|---|
| `HUGO_PARAMS_GISCUS_REPO` | `data-repo` |
| `HUGO_PARAMS_GISCUS_REPOID` | `data-repo-id` |
| `HUGO_PARAMS_GISCUS_CATEGORY` | `data-category` |
| `HUGO_PARAMS_GISCUS_CATEGORYID` | `data-category-id` |

GitHub Pages: set `GISCUS_REPO`, `GISCUS_REPO_ID`, `GISCUS_CATEGORY` and `GISCUS_CATEGORY_ID` as variables
(public values, not secrets) on the `github-pages` environment; `pages.yml` maps them to the
`HUGO_PARAMS_*` names above. `REPOID` is the base64 node ID and ends in `=`. Vercel and Cloudflare
Pages build with Hugo directly, so set the full `HUGO_PARAMS_GISCUS_*` names in their dashboards.
