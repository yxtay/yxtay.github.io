#!/bin/sh
# Build the site with a baseURL matching where this build is served.
#
# Hugo writes every absolute URL (canonical, og:url, sitemap.xml, RSS, share
# links) from baseURL alone, so a preview built with config.yaml's production
# baseURL links back to production. Resolve the base URL per host:
#
#   HUGO_BASEURL      explicit override, wins everywhere (Hugo's own variable)
#   Cloudflare Pages  non-main branch  -> $CF_PAGES_URL    (full URL, incl. scheme)
#   Vercel            non-production   -> $VERCEL_BRANCH_URL, else $VERCEL_URL (host only)
#   everything else   GitHub Actions, both hosts' production branch, local
#                     -> config.yaml's baseURL
set -eu
cd "$(dirname "$0")"

base="${HUGO_BASEURL:-}"

if [ -z "$base" ] && [ "${CF_PAGES:-}" = 1 ]; then
  base="${CF_PAGES_URL:-}"
fi

if [ -z "$base" ] && [ -n "${VERCEL_ENV:-}" ] && [ "$VERCEL_ENV" != production ]; then
  if [ "$VERCEL_ENV" != production ]; then
    base="${VERCEL_BRANCH_URL:-${VERCEL_URL:-}}"
  else
    base="${VERCEL_URL:-}"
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
