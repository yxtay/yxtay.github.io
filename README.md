# yxtay.github.io

Personal blog: thoughts on applied data science and machine learning engineering.

Built with [Hugo](https://gohugo.io/) and the [PaperMod](https://github.com/adityatelange/hugo-PaperMod) theme, deployed to GitHub Pages.

## Requirements

- Hugo >= 0.158.0 (PaperMod's minimum)

The theme is vendored in `themes/PaperMod`, so no `git submodule` or Go toolchain is needed.

## Usage

```bash
hugo server      # http://localhost:1313
./build.sh       # output in public/, baseURL per host (see AGENTS.md)
```

## Writing

Posts live in `content/blog/`. Start from `templates/post.md`, which defines the frontmatter;
the workflow and standard are in [CONTRIBUTING.md](CONTRIBUTING.md).

Set `math: true` in a post's frontmatter to load KaTeX on that page.

## Comments

Comments use [giscus](https://giscus.app/), configured under `params.giscus` in `config.yaml`.
The widget renders nothing until `repo` and `repoId` are set. The IDs are public (they appear in
page HTML), so they live in the config rather than in env vars or secrets. `repoId` is base64 and
ends in `=`. The giscus GitHub App must be installed on the repo.
