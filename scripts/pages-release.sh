#!/usr/bin/env bash
# Makes the static site ready to be published: the export, its checks, and the folder.
#
#   bash scripts/pages-release.sh [DIR]     DIR: where the site goes, tmp/pages by default
#
# It is the one command after any change to a component, an example, a guide or the docs app.
# PAGES_URL and PAGES_BASE say where the site will stand. It publishes nothing: the last line
# says what to push.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PAGES_URL="${PAGES_URL:-https://algolab-cloud.github.io/mojaui}"
export PAGES_BASE="${PAGES_BASE-/mojaui}"
mkdir -p "$(dirname "${1:-$root/tmp/pages}")"
dir="$(cd "$(dirname "${1:-$root/tmp/pages}")" && pwd)/$(basename "${1:-pages}")"

cd "$root"
bash scripts/name-gate.sh
(cd docs && mix moja_ui.docs.export --out "$dir" --base "$PAGES_BASE" --url "$PAGES_URL")
bash scripts/pages-check.sh "$dir"

printf '\n%s files, %s. Ready in %s, for the branch that GitHub Pages serves.\n' \
  "$(find "$dir" -type f | wc -l | tr -d ' ')" "$(du -sh "$dir" | cut -f1)" "$dir"
if [ -n "$PAGES_BASE" ]; then
  echo "Copy its 404.html to the root of that branch as well: GitHub Pages shows only that one."
fi
