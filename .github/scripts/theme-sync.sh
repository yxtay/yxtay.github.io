#!/usr/bin/env bash
# Compare the COMMITTED themes/PaperMod/ against upstream master HEAD.
# stdout: NOCHANGE | "SYNC <old> <new> <docs|code>" then the changed paths.
# The working tree is never diffed against itself -- after a copy that is always empty.
set -euo pipefail

UPSTREAM="${UPSTREAM:-https://github.com/adityatelange/hugo-PaperMod}"
THEME=themes/PaperMod
MARKER=.papermod-commit

old=$(cat "$MARKER" 2>/dev/null || echo unknown)
new=$(git ls-remote "$UPSTREAM" HEAD | cut -f1)

work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
mkdir -p "$work/old" "$work/new"
[ -d "$THEME" ] && git archive HEAD "$THEME" | tar -x -C "$work/old" --strip-components=2
git clone -q --depth 1 "$UPSTREAM" "$work/up"
git -C "$work/up" archive HEAD | tar -x -C "$work/new"

# Path+hash every file in both trees. A differing, added or deleted file shows up
# as a line. Exact, and independent of diff's wording. `diff` exits 1 on any
# difference, hence the `|| true`.
listing() { (cd "$1" && find . -type f -print0 | sort -z | xargs -0 md5sum); }
changed=$( { diff <(listing "$work/old") <(listing "$work/new") || true; } |
           awk '/^[<>]/{print $3}' | sed 's|^\./||' | sort -u)

if [ -z "$changed" ]; then
  echo "$new" >"$MARKER"
  echo NOCHANGE
  exit 0
fi

# `code` if anything a reader can see changed; `docs` only for prose/metadata.
kind=docs
while IFS= read -r f; do
  case "$f" in
    README.md|LICENSE|go.mod|go.sum|.github/*|images/*|.editorconfig|.gitignore) ;;
    *) kind=code; break ;;
  esac
done <<< "$changed"

rm -rf "$THEME" && mkdir -p "$THEME" && cp -a "$work/new/." "$THEME/"
echo "$new" >"$MARKER"
echo "SYNC $old $new $kind"
printf '%s\n' "$changed" | head -40
