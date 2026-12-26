#!/usr/bin/env bash
# Checks the static site as a reader would meet it.
#
#   bash scripts/pages-check.sh [DIR]     DIR: an exported site; without it, one is exported
#
# DIR is served as GitHub Pages does (scripts/pages-serve.mjs) under PAGES_BASE (/mojaui) on
# PAGES_PORT (4182), and the docs app itself runs beside it on LIVE_PORT (4181). Then
#
#   1. every page and every example is opened in Chromium and in WebKit: no error on the
#      console, no failed request, no WebSocket, nothing outside the base path, no empty
#      example, nothing that moves (e2e/static/open.mjs);
#   2. every example is pressed, typed into and chosen from on both sites, in English and in
#      Kiswahili, and has to look the same afterwards (e2e/static/compare.mjs);
#   3. the browser tests of the docs app run on the files (e2e/tests, with axe), in the
#      browsers that PAGES_TESTS names ("chromium webkit"). Where a browser plays no sound even
#      on a blank page, the tests that need one are left out and named at the end.
#
# At most PAGES_WORKERS (6) browser pages at a time. Exit status 0 means that all that
# can run here passed.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
base="${PAGES_BASE-/mojaui}"
port="${PAGES_PORT:-4182}"
live="${LIVE_PORT:-4181}"
workers="${PAGES_WORKERS:-6}"
work="$(mktemp -d "${TMPDIR:-/tmp}/moja_ui_pages.XXXXXX")"
servers=()
failed=0
not_run=

say() { printf '\n==> %s\n' "$*"; }
stop() { printf '\npages-check: %s\n' "$*" >&2; exit 1; }
cleanup() {
  for server in "${servers[@]:-}"; do [ -z "$server" ] || kill "$server" 2>/dev/null; done
  rm -rf "$work"
}
trap cleanup EXIT
# A Mac that falls asleep on the way fails the tests that were running.
if command -v caffeinate >/dev/null; then caffeinate -ims -w $$ & fi
trap 'exit 1' INT TERM

for used in "$port" "$live"; do
  if curl -s -o /dev/null "http://localhost:$used/"; then stop "something answers on port $used already"; fi
done

dir="${1:-}"
if [ -z "$dir" ]; then
  dir="$work/site"
  say "export"
  (cd "$root/docs" && mix moja_ui.docs.export --out "$dir" --base "$base" --url "${PAGES_URL:-https://algolab-cloud.github.io/mojaui}") || exit 1
fi

say "both sites"
export MIX_ENV=prod SECRET_KEY_BASE="$(openssl rand -hex 48)"
(cd "$root/docs" && mix assets.build >"$work/assets" 2>&1) || { cat "$work/assets"; exit 1; }
(cd "$root/docs" && PHX_SERVER=true PHX_HOST=localhost PORT="$live" exec mix run --no-compile --no-halt >"$work/live" 2>&1) &
servers+=($!)
node "$root/scripts/pages-serve.mjs" "$dir" --base "$base" --port "$port" >"$work/files" 2>&1 &
servers+=($!)
unset MIX_ENV SECRET_KEY_BASE
site="http://localhost:$port$base"
for url in "http://localhost:$live/" "$site/"; do
  curl -s -o /dev/null --retry 60 --retry-delay 1 --retry-connrefused "$url" || { cat "$work/live"; stop "$url does not answer"; }
done

# Runs a command in parts side by side: `parts NAME HOW-MANY COMMAND…`, with {i} for the part.
parts() {
  local name="$1" many="$2" pids=() i; shift 2
  say "$name"
  for ((i = 1; i <= many; i++)); do "${@//\{i\}/$i}" >"$work/part-$i" 2>&1 & pids+=($!); done
  local bad=0
  for i in "${!pids[@]}"; do wait "${pids[$i]}" || bad=1; done
  for ((i = 1; i <= many; i++)); do
    if [ "$bad" = 1 ]; then grep -vE '^ +(✓|-) ' "$work/part-$i" | tail -n 150
    else grep -E 'pages opened|most to load|moved once|examples:|[0-9]+ (passed|skipped|flaky)' "$work/part-$i"; fi
  done
  [ "$bad" = 0 ] || failed=1
}

cd "$root/e2e"
each=$(( workers > 1 ? workers / 2 : 1 ))
for browser in chromium webkit; do
  parts "every page in $browser" 2 node static/open.mjs "$dir" "$site" --browser "$browser" --workers "$each" --part "{i}/2"
done
for locale in en sw; do
  # A pair of pages for each worker.
  parts "every example beside the live one ($locale)" 3 \
    node static/compare.mjs "http://localhost:$live" "$site" --locale "$locale" --workers "$(( workers > 5 ? workers / 3 : 1 ))" --part "{i}/3"
done
export E2E_STATIC_BASE="$base" E2E_DOCS_URL="http://localhost:$port"
for browser in ${PAGES_TESTS:-chromium webkit}; do
  only=()
  node static/sound.mjs "$browser"
  if [ $? = 3 ]; then
    list="$(./node_modules/.bin/playwright test --project "$browser" --grep @sound --list | grep -F "[$browser]")"
    [ -n "$list" ] || stop "no test has the tag @sound"
    not_run+="$list"$'\n'
    only=(--grep-invert @sound)
    say "$browser plays no sound on this machine, not even on a blank page: $(wc -l <<<"$list" | tr -d ' ') tests CANNOT RUN HERE"
    printf '%s\n' "$list"
  fi
  parts "the browser tests on the files, $browser" 2 \
    ./node_modules/.bin/playwright test --project "$browser" --workers "$each" --shard "{i}/2" --output "$work/results-{i}" ${only[@]+"${only[@]}"}
done

if [ -n "$not_run" ]; then
  say "could not run here, and did not pass ($(printf '%s' "$not_run" | wc -l | tr -d ' ')): no sound plays in this browser on this machine"
  printf '%s' "$not_run"
fi
if [ "$failed" != 0 ]; then stop "FAILED"; fi
if [ -n "$not_run" ]; then say "all that could run here passed"; else say "all passed"; fi
