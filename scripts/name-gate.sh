#!/usr/bin/env bash
# The name gate (plan 12): no product, customer or company name may appear in
# the tree, except in LICENSE and README.md.
#
# The pattern is built from pieces, so this script (and the CI file that calls
# it) never contains a forbidden word and cannot match itself.
#
# Prints every hit as `path:line:text`. Exits 1 on any hit, 0 on none.
#
# Untracked files that are not ignored are searched too, so a new file is
# checked before it is committed.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

a1="moja"
a2="line"
b1="baha"
b2="ri"
c1="gos"
c2="oft"
d1="algo"
d2="lab"
d3=" direct"

others="${a1}${a2}|${c1}${c2}|${d1}${d2}${d3}"

# One of the names is also the Kiswahili word for the sea. Only in the names of the emoji, which
# are data of Unicode, and in their built copies it may stand; the other names may not.
words=()
while IFS= read -r file; do
  words+=("$file")
done < <(git grep -lF --untracked -e "uso unaokenua|kenua|kukenua" -- \
  js/src/shared/emoji_sw.js 'priv/static/moja_ui/chunk-*.js' 'go/moja/js/widgets/chunk-*.js' || true)

# search PATTERN PATHSPEC…: prints the hits; says whether there were any
found=0
search() {
  local pattern=$1 hits status=0
  shift
  hits=$(git grep -nEi --untracked -e "$pattern" -- "$@") || status=$?
  if [ "$status" -eq 0 ]; then
    printf '%s\n' "$hits"
    found=1
  elif [ "$status" -ne 1 ]; then
    echo "name-gate: git grep failed with status ${status}" >&2
    exit "$status"
  fi
}

search "${others}|${b1}${b2}" . ':!LICENSE' ':!README.md' "${words[@]/#/:!}"
if [ "${#words[@]}" -gt 0 ]; then search "$others" "${words[@]}"; fi
exit "$found"
