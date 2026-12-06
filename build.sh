#!/bin/sh
# Build the site with a baseURL matching where this build is served.
#
# Hugo writes every absolute URL (canonical, og:url, sitemap.xml, RSS, share
# links) from baseURL alone, so every host needs its own:
#
#   GitHub Pages, local               config.yaml  https://yxtay.github.io/
#   Cloudflare Pages, main branch     https://yxtay.pages.dev/   (no stable env var exists)
#   Cloudflare Pages, other branch    $CF_PAGES_URL         <commit>.<project>.pages.dev
#   Vercel, production                $VERCEL_PROJECT_PRODUCTION_URL, else https://yxtay.vercel.app/
#   Vercel, preview                   $VERCEL_BRANCH_URL, else $VERCEL_URL
#
# HUGO_BASEURL overrides all of it (Hugo's own variable; a -b flag beats both).
set -eu
cd "$(dirname "$0")"

# Report what the host injected, so a production deploy's log settles the value
# of the per-deployment URLs on this project instead of relying on the docs.
echo "build.sh: CF_PAGES=${CF_PAGES:-} CF_PAGES_BRANCH=${CF_PAGES_BRANCH:-} CF_PAGES_URL=${CF_PAGES_URL:-}"
echo "build.sh: VERCEL_ENV=${VERCEL_ENV:-} VERCEL_URL=${VERCEL_URL:-} VERCEL_BRANCH_URL=${VERCEL_BRANCH_URL:-} VERCEL_PROJECT_PRODUCTION_URL=${VERCEL_PROJECT_PRODUCTION_URL:-}"

base="${HUGO_BASEURL:-}"

if [ -z "$base" ] && [ "${CF_PAGES:-}" = 1 ]; then
  if [ "${CF_PAGES_BRANCH:-}" = "${PRODUCTION_BRANCH:-main}" ]; then
    base="https://yxtay.pages.dev/"
  else
    base="${CF_PAGES_URL:-}"          # full URL, scheme included
  fi
fi

if [ -z "$base" ] && [ -n "${VERCEL_ENV:-}" ]; then
  if [ "${VERCEL_ENV}" = production ]; then
    # Stable production domain; set on previews too, so a dashboard domain
    # change needs no commit here.
    base="${VERCEL_PROJECT_PRODUCTION_URL:-yxtay.vercel.app}"
  else
    base="${VERCEL_BRANCH_URL:-${VERCEL_URL:-}}"   # host only, no scheme
  fi
fi

if [ -z "$base" ]; then
  echo "build.sh: baseURL from config.yaml"
  hugo build --gc --minify
elif echo "$base" | grep -q '://'; then
  echo "build.sh: baseURL $base"
  hugo build --gc --minify -b "$base"
else
  echo "build.sh: baseURL https://$base"
  hugo build --gc --minify -b "https://$base"
fi
