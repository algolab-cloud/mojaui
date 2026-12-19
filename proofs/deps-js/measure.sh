#!/bin/sh
# Proof M0-02 measurements. Uses only the host's own esbuild binary (the one
# `mix esbuild.install` downloaded), never node. Run after `mix assets.build`
# in host/. Writes scratch output to $OUT (default: a new temp directory).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
host="$here/host"
esbuild=$(ls "$host"/_build/esbuild-* | head -1)
OUT=${OUT:-$(mktemp -d)}
# The same NODE_PATH as host/config/config.exs (deps/, the stand-in parent of
# fake_pkg, the build path).
NP="$host/deps:$here:$host/_build/dev"
MARK1='data-ui-sdk-announcer'
MARK2='waitUntil() can only be called while the event dispatches.'

count() { grep -o -F "$1" "$2" | wc -l | tr -d ' '; }
gz() { gzip -9 -c "$1" | wc -c | tr -d ' '; }
kb() { awk -v b="$1" 'BEGIN { printf "%.1f", b / 1024 }'; }
build() { # entry outfile [extra args]
  e=$1; o=$2; shift 2
  (cd "$host/assets" && NODE_PATH="$NP" "$esbuild" "$e" --bundle --target=es2022 --log-level=warning --outfile="$o" "$@")
}

echo "esbuild: $("$esbuild" --version) ($esbuild)"
echo "scratch: $OUT"
echo

echo "## Q1: import forms"
build js/sizes/select.js "$OUT/q1-exports.js" && echo 'import "fake_pkg/select"                          -> resolves (exports map)'
if build js/sizes/select_by_path.js "$OUT/q1-path.js" 2>"$OUT/q1-path.err"; then
  echo 'import "fake_pkg/priv/static/fake_pkg/select.js" -> resolves'
else
  echo 'import "fake_pkg/priv/static/fake_pkg/select.js" -> FAILS:'
  grep -m2 -e ERROR -e 'not exported' "$OUT/q1-path.err" | sed 's/^/    /'
fi
printf 'import "fake_pkg/nope"\n' > "$host/assets/js/sizes/_nope.js"
if build js/sizes/_nope.js "$OUT/q1-nope.js" 2>"$OUT/q1-nope.err"; then
  echo 'import "fake_pkg/nope" -> resolves (unexpected)'
else
  echo 'import "fake_pkg/nope" -> FAILS (control: the exports map is enforced):'
  grep -m2 -e ERROR -e 'not exported' "$OUT/q1-nope.err" | sed 's/^/    /'
fi
rm -f "$host/assets/js/sizes/_nope.js"
echo

echo "## Q2: one copy of the shared core (markers: \"$MARK1\" / \"$MARK2\")"
for f in select.js menu.js; do
  echo "fake_pkg/$f: $(count "$MARK1" "$here/fake_pkg/priv/static/fake_pkg/$f") / $(count "$MARK2" "$here/fake_pkg/priv/static/fake_pkg/$f")"
done
echo "fake_pkg chunks (all): $(cat "$here"/fake_pkg/priv/static/fake_pkg/chunk-*.js | grep -o -F "$MARK1" | wc -l | tr -d ' ')"
build js/sizes/both.js "$OUT/both.js"
echo "host bundle, select + menu (sizes/both.js): $(count "$MARK1" "$OUT/both.js") / $(count "$MARK2" "$OUT/both.js")"
echo "host app.js (/): $(count "$MARK1" "$host/priv/static/assets/js/app.js") / $(count "$MARK2" "$host/priv/static/assets/js/app.js")"
echo "host app_colocated.js (/colocated): $(count "$MARK1" "$host/priv/static/assets/js/app_colocated.js") / $(count "$MARK2" "$host/priv/static/assets/js/app_colocated.js")"
echo "host split output, all files (/split): $(cat "$host"/priv/static/assets/split/*.js | grep -o -F "$MARK1" | wc -l | tr -d ' ') / $(cat "$host"/priv/static/assets/split/*.js | grep -o -F "$MARK2" | wc -l | tr -d ' ')"
# Control: the same package built WITHOUT --splitting (each entry carries its
# own copy of the core). The host bundle then holds two copies.
ctl="$OUT/control/fake_pkg"
mkdir -p "$ctl/priv/static/fake_pkg"
cp "$here/fake_pkg/package.json" "$ctl/"
(cd "$here/fake_pkg" && NODE_PATH="$here/../../js/node_modules" "$esbuild" src/select.js src/menu.js \
  --bundle --format=esm --target=es2022 --log-level=warning --outdir="$ctl/priv/static/fake_pkg")
(cd "$host/assets" && NODE_PATH="$host/deps:$OUT/control" "$esbuild" js/sizes/both.js --bundle --target=es2022 --log-level=warning --outfile="$OUT/control-both.js")
echo "control (package built without splitting), host select + menu: $(count "$MARK1" "$OUT/control-both.js") / $(count "$MARK2" "$OUT/control-both.js")"
echo

echo "## Q3: sizes (host esbuild, --bundle --minify --target=es2022, then gzip -9)"
echo "| Host bundle | Minified KB | Gzipped KB |"
echo "|---|---:|---:|"
for w in select menu both; do
  build "js/sizes/$w.js" "$OUT/$w.min.js" --minify
  b=$(wc -c < "$OUT/$w.min.js" | tr -d ' ')
  echo "| $w | $(kb "$b") | $(kb "$(gz "$OUT/$w.min.js")") |"
done
build js/app.js "$OUT/app.min.js" --minify
echo "| whole app.js (LiveView + topbar + select + menu) | $(kb "$(wc -c < "$OUT/app.min.js" | tr -d ' ')") | $(kb "$(gz "$OUT/app.min.js")") |"
printf 'import "./live"\n' > "$host/assets/js/_base.js"
build js/_base.js "$OUT/base.min.js" --minify
rm -f "$host/assets/js/_base.js"
echo "| app.js without widgets (LiveView + topbar) | $(kb "$(wc -c < "$OUT/base.min.js" | tr -d ' ')") | $(kb "$(gz "$OUT/base.min.js")") |"
echo

echo "## Q5: split build (--splitting --format=esm --minify): files and gzipped KB"
mkdir -p "$OUT/split"
(cd "$host/assets" && NODE_PATH="$NP" "$esbuild" js/app_split.js --bundle --splitting --format=esm --minify --target=es2022 --log-level=warning --outdir="$OUT/split")
for f in "$OUT"/split/*.js; do echo "- $(basename "$f"): $(kb "$(gz "$f")") KB gz"; done
