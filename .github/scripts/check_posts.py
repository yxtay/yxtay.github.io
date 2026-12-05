#!/usr/bin/env python3
"""Validate posts in content/blog before they can be published.

The blog is written by an agent as often as by a human, and `hugo build` succeeds on a
post that is missing its `description`, still carries template comments, or is dated in
the future. That last one is the dangerous case: a future date silently excludes the post
from the build, and since nothing rebuilds on a schedule the post stays invisible until
someone touches the repo.

Checks, all on `content/blog/*.md`, all errors:
  - frontmatter has title, date, tags, description
  - `draft: true` is absent (a draft is excluded from the build, so CI would validate nothing)
  - the date matches the filename prefix
  - the date is not in the future (by more than GRACE_DAYS)
  - no HTML comments remain (they are stripped from the page but leak into index.xml/JSON)
  - every non-absolute image reference resolves under static/

Usage: python3 .github/scripts/check_posts.py [--root DIR]
Exit 0 clean, 1 findings.
"""

from __future__ import annotations

import argparse
import datetime as dt
import re
import sys
from pathlib import Path

# A post dated slightly ahead of "today" is almost always a timezone artefact, not intent.
GRACE_DAYS = 1
REQUIRED = ("title", "date", "tags", "description")
FILENAME_RE = re.compile(r"^(\d{4}-\d{2}-\d{2})-[a-z0-9]+(?:-[a-z0-9]+)*\.md$")
FRONTMATTER_RE = re.compile(r"\A---\n(.*?)\n---\n", re.S)
IMAGE_RE = re.compile(r"!\[[^\]]*\]\(([^)\s]+)")
COMMENT_RE = re.compile(r"<!--.*?-->", re.S)


def parse_frontmatter(text: str) -> dict[str, str] | None:
    """Minimal YAML frontmatter reader: top-level `key: value` pairs only."""
    m = FRONTMATTER_RE.match(text)
    if not m:
        return None
    fields: dict[str, str] = {}
    for line in m.group(1).splitlines():
        if not line or line[0] in " \t#-":
            continue
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        fields[key.strip()] = value.strip().strip("\"'")
    return fields


def check_post(path: Path, root: Path, today: dt.date) -> list[str]:
    problems: list[str] = []
    name = path.name
    text = path.read_text(encoding="utf-8")

    fn = FILENAME_RE.match(name)
    if not fn:
        problems.append("filename is not YYYY-MM-DD-slug.md (lowercase kebab-case slug)")
    file_date = fn.group(1) if fn else None

    fm = parse_frontmatter(text)
    if fm is None:
        problems.append("no --- frontmatter block")
        return problems

    for key in REQUIRED:
        if not fm.get(key):
            problems.append(f"frontmatter is missing `{key}`")

    if fm.get("draft", "").lower() in ("true", "yes"):
        problems.append("`draft: true` — a draft is excluded from the build, so CI cannot check it")

    date_value = fm.get("date", "")
    post_date = None
    if date_value:
        try:
            post_date = dt.date.fromisoformat(date_value)
        except ValueError:
            problems.append(f"`date: {date_value}` is not YYYY-MM-DD")
    if post_date is not None:
        if file_date and post_date.isoformat() != file_date:
            problems.append(f"`date: {date_value}` does not match filename date {file_date}")
        if post_date > today + dt.timedelta(days=GRACE_DAYS):
            problems.append(
                f"`date: {date_value}` is in the future — the post would be silently "
                "excluded from the build"
            )

    body = FRONTMATTER_RE.sub("", text, count=1)
    comment = COMMENT_RE.search(body)
    if comment:
        first = comment.group(0).splitlines()[0][:60]
        problems.append(f"unremoved HTML comment leaks into RSS/JSON search: {first}")

    for ref in IMAGE_RE.findall(body):
        if ref.startswith(("http://", "https://", "//", "data:")):
            continue
        candidate = root / "static" / ref.lstrip("/")
        if not candidate.is_file():
            problems.append(f"image reference does not resolve: {ref}")

    return problems


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--root", default=".", help="site root (default: cwd)")
    ap.add_argument("--today", help="override today's date (YYYY-MM-DD), for tests")
    args = ap.parse_args()

    root = Path(args.root)
    today = dt.date.fromisoformat(args.today) if args.today else dt.date.today()
    posts = sorted((root / "content" / "blog").glob("*.md"))
    if not posts:
        print("no posts found — check --root", file=sys.stderr)
        return 1

    findings = 0
    for post in posts:
        problems = check_post(post, root, today)
        for p in problems:
            findings += 1
            print(f"::error file={post.relative_to(root)}::{p}")

    print(f"checked {len(posts)} post(s), {findings} finding(s)")
    return 1 if findings else 0


if __name__ == "__main__":
    sys.exit(main())
