#!/bin/sh
# Build the site with a baseURL matching where this build is served.
#
# Hugo writes every absolute URL (canonical, og:url, sitemap.xml, RSS, share
# links) from baseURL alone, so a Cloudflare or Vercel build would otherwise
# advertise https://yxtay.github.io/. Each host serves its own domain:
#
#   Github Pages   config.yaml  https://yxtay.github.io/   (also local builds)
#   Cloudflare     https://yxtay.pages.dev/
#   Vercel         https://yxtay.vercel.app/
#
# Previews use their host's domain too, so there is one canonical per host and
# no third domain. HUGO_BASEURL overrides all of it (Hugo's own variable).
set -eu
cd "$(dirname "$0")"

base="${HUGO_BASEURL:-}"

if [ -z "$base" ] && [ "${CF_PAGES:-}" = 1 ]; then
  base="https://yxtay.pages.dev/"
fi

if [ -z "$base" ] && [ -n "${VERCEL_ENV:-}" ]; then
  base="https://yxtay.vercel.app/"
fi

if [ -z "$base" ]; then
  echo "build.sh: baseURL from config.yaml"
  hugo build --gc --minify
else
  echo "build.sh: baseURL $base"
  hugo build --gc --minify -b "$base"
fi
