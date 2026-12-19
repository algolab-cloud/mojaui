#!/bin/sh
# Builds priv/static/fake_pkg/ from src/ with the esbuild pinned in ../../../js
# (the same flags plan 6.3 gives js/build.mjs). Run from anywhere.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
js="$here/../../../js"
rm -f "$here"/priv/static/fake_pkg/*.js
cd "$here"
NODE_PATH="$js/node_modules" "$js/node_modules/.bin/esbuild" \
  src/select.js src/menu.js \
  --bundle --splitting --format=esm --target=es2022 \
  --chunk-names=chunk-[hash] \
  --outdir=priv/static/fake_pkg
