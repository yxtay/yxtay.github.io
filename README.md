# yxtay.github.io

Personal blog: thoughts on applied data science and machine learning engineering.

Built with [Jekyll](https://jekyllrb.com/) and the
[Minimal Mistakes](https://github.com/mmistakes/minimal-mistakes) theme, deployed to
GitHub Pages.

## Requirements

- Ruby 3.4 and Bundler

The theme is vendored in this repository (`_sass`, `_includes`, `_layouts`, `_data`,
`assets`), so no gem-installed theme and no `remote_theme` are needed.

## Usage

```bash
bundle install
bundle exec jekyll serve   # http://localhost:4000
bundle exec jekyll build   # output in _site/
```

## Writing

Posts live in `_posts/` as `YYYY-MM-DD-slug.md` and are published at
`/blog/YYYY-MM-DD-slug/`:

```yaml
---
title: "Post title"
date: 2020-06-30
tags: [python]
excerpt: "One-line summary used for listings and social cards."
---
```

Set `math: true` in a post's frontmatter to load KaTeX on that page.

## Comments

Comments use [giscus](https://giscus.app/), already wired into the theme. Set
`comments.provider: giscus` in `_config.yml` and fill in `comments.giscus.repo_id`,
`category_name` and `category_id`. `repository` must also be set, since giscus reads
the repo name from it. Nothing renders while the provider is blank.
