#!/usr/bin/env bash
# Compile packs-src/<pack>/*.json into fresh LevelDB packs in packs/<pack>/.
# Builds into a temp dir first so the result has no stale LOCK/LOG.old/MANIFEST files.
# Usage: tools/build-packs.sh [pack-name ...]   (default: every folder in packs-src/)
set -euo pipefail
cd "$(dirname "$0")/.."
[ -d tools/node_modules ] || (cd tools && npm ci)
packs=("$@"); [ ${#packs[@]} -gt 0 ] || packs=($(ls packs-src))
for p in "${packs[@]}"; do
  tmp="$(mktemp -d)"
  node tools/pack.mjs "packs-src/$p" "$tmp/$p"
  rm -rf "packs/$p"; mkdir -p packs; mv "$tmp/$p" "packs/$p"; rmdir "$tmp"
  echo "built packs/$p: $(ls packs/$p | tr '\n' ' ')"
done
