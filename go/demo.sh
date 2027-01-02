#!/usr/bin/env bash
# Builds the stylesheet and starts the demo: ./demo.sh [-addr localhost:4150]
#
# Needs Go and Tailwind's standalone program, 4.3.0. It is taken from
# $TAILWINDCSS, or from the docs app (`cd docs && mix tailwind.install`), or
# from the PATH.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"

if [ -z "${TAILWINDCSS:-}" ]; then
  TAILWINDCSS=tailwindcss
  for found in ../docs/_build/tailwind-*; do
    [ -x "$found" ] && TAILWINDCSS="$found"
  done
fi
command -v "$TAILWINDCSS" >/dev/null || {
  echo "demo.sh: no Tailwind: set TAILWINDCSS to its standalone program" >&2
  exit 1
}

"$TAILWINDCSS" --input cmd/demo/assets/input.css --output cmd/demo/assets/app.css --minify
exec go run ./cmd/demo "$@"
