#!/usr/bin/env bash
# Sync the vendored themes/PaperMod/ from upstream master.
# stdout protocol:
#   NOCHANGE                              -- vendored tree already matches upstream HEAD
#   SYNC <old> <new> <docs|code>          -- line 1
#   <changed path>                        -- lines 2..
#
# Nothing auto-merges. `docs` only means the diff cannot change what a reader sees,
# so a human can merge it without looking; `code` means look before merging.
# Exit 0 on both outcomes; non-zero only on a real error.
set -euo pipefail

UPSTREAM="${UPSTREAM:-https://github.com/adityatelange/hugo-PaperMod}"
THEME_DIR="themes/PaperMod"
MARKER=".papermod-commit"

new_sha=$(git ls-remote "$UPSTREAM" HEAD | cut -f1)
old_sha=$(cat "$MARKER" 2>/dev/null || echo unknown)

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/committed" "$work/new"

# Compare the COMMITTED tree against upstream, never the working tree against
# itself: after a copy the working tree *is* upstream, so that diff is always
# empty and would report a clean state for a genuinely divergent vendored theme.
if git cat-file -e "HEAD:$THEME_DIR" 2>/dev/null; then
  git archive HEAD "$THEME_DIR" | tar -x -C "$work/committed" --strip-components=2
fi

git clone -q --depth 1 "$UPSTREAM" "$work/upstream"
git -C "$work/upstream" archive HEAD | tar -x -C "$work/new"

if diff -rq "$work/committed" "$work/new" >"$work/diff.txt" 2>&1; then
  if [ "$new_sha" != "$old_sha" ]; then echo "$new_sha" >"$MARKER"; fi
  echo "NOCHANGE"
  exit 0
fi

# diff -rq emits three shapes: "Files A and B differ", "Only in new[/sub]: name",
# "Only in committed[/sub]: name". Normalise all of them to theme-relative paths,
# expanding "Only in <dir>" entries so a new directory lists its files, not itself.
changed=$(
  while IFS= read -r line; do
    case "$line" in
      "Files $work/committed/"*" differ")
        printf '%s\n' "${line#"Files $work/committed/"}" | sed -e 's| and .* differ$||'
        ;;
      "Only in $work/new"*)
        dir=${line#Only in $work/new}; dir=${dir%%: *}
        name=${line##*: }
        rel="${dir#/}"; rel="${rel#/}/$name"
        if [ -d "$work/new$dir/$name" ]; then
          (cd "$work/new$dir/$name" && find . -type f | sed "s|^\./|$rel/|")
        else
          printf '%s\n' "$rel"
        fi
        ;;
      "Only in $work/committed"*)
        dir=${line#Only in $work/committed}; dir=${dir%%: *}
        name=${line##*: }
        rel="${dir#/}"; rel="${rel#/}/$name"
        if [ -d "$work/committed$dir/$name" ]; then
          (cd "$work/committed$dir/$name" && find . -type f | sed "s|^\./|DELETED $rel/|")
        else
          printf 'DELETED %s\n' "$rel"
        fi
        ;;
    esac
  done <"$work/diff.txt" | sed -e 's|^/||' | sort -u
)

rm -rf "$THEME_DIR"
mkdir -p "$THEME_DIR"
cp -a "$work/new/." "$THEME_DIR/"
echo "$new_sha" > "$MARKER"

# `docs` only when nothing a reader sees can change. layouts/, assets/, i18n/ are
# user-visible by definition, a CSS-only change is exactly the class a passing build
# cannot catch, and theme.toml carries `min_version` (a bump can demand a Hugo
# upgrade across three separate pins), so all of those are `code`.
kind=docs
while IFS= read -r f; do
  case "${f#DELETED }" in
    README.md|LICENSE|go.mod|go.sum|.github/*|images/*|.editorconfig|.gitignore) ;;
    *) kind=code; break ;;
  esac
done <<< "$changed"

echo "SYNC $old_sha $new_sha $kind"
printf '%s\n' "$changed"
