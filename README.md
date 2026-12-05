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

Posts live in `content/blog/`; the writing workflow and standard are in [CONTRIBUTING.md](CONTRIBUTING.md):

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

Comments use [giscus](https://giscus.app/), configured under `params.giscus` in `config.yaml`.
The widget renders nothing until `repo` and `repoId` are set. The IDs are public (they appear in
page HTML), so they live in the config rather than in env vars or secrets. `repoId` is base64 and
ends in `=`. The giscus GitHub App must be installed on the repo.
