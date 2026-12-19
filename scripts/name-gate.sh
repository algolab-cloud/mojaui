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

pattern="${a1}${a2}|${b1}${b2}|${c1}${c2}|${d1}${d2}${d3}"

status=0
hits=$(git grep -nEi --untracked -e "$pattern" -- . ':!LICENSE' ':!README.md') || status=$?

if [ "$status" -eq 0 ]; then
  printf '%s\n' "$hits"
  exit 1
elif [ "$status" -eq 1 ]; then
  exit 0
else
  echo "name-gate: git grep failed with status ${status}" >&2
  exit "$status"
fi
