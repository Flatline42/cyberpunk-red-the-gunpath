#!/usr/bin/env bash
# Usage: tools/release.sh 2.0.0 [--yes]
# Bumps module.json version, commits, tags vX.Y.Z and pushes -> GitHub Actions builds the release.
set -euo pipefail
cd "$(dirname "$0")/.."

ver="${1:-}"; [[ "$ver" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.]+)?$ ]] || { echo "usage: $0 X.Y.Z[-pre] [--yes]"; exit 1; }
tag="v$ver"

[ "$(git rev-parse --abbrev-ref HEAD)" = main ] || { echo "Not on main"; exit 1; }
git diff --quiet && git diff --cached --quiet || { echo "Uncommitted changes to tracked files; commit or stash first"; exit 1; }
git fetch -q origin
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "main is not in sync with origin/main"; exit 1; }
git rev-parse -q --verify "refs/tags/$tag" >/dev/null && { echo "Tag $tag already exists"; exit 1; }

echo "Current version: $(jq -r .version module.json)  ->  $ver"
if [ "${2:-}" != "--yes" ]; then read -rp "Commit, tag $tag and push? [y/N] " a; [ "$a" = y ] || exit 1; fi

if [ "$(jq -r .version module.json)" != "$ver" ]; then
  jq --arg v "$ver" '.version = $v' module.json > module.json.tmp && mv module.json.tmp module.json
  git add module.json
  git commit -m "Release $tag"
fi
git tag -a "$tag" -m "Release $tag"
git push origin main "$tag"
echo "Pushed. Watch: gh run watch  |  gh release view $tag"
