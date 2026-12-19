#!/usr/bin/env bash
# Runs the Playwright suite inside the Playwright container (plan 8.6), against
# the docs app running on this machine.
#
#   bash scripts/e2e-docker.sh                               # the whole suite
#   bash scripts/e2e-docker.sh tests/harness.spec.ts         # one file
#   bash scripts/e2e-docker.sh --project='visual-*'          # the visual projects
#   bash scripts/e2e-docker.sh --project='visual-*' --update-snapshots   # baselines
#
# Every argument is passed to `playwright test`. Screenshot baselines are made
# here and only here, never on a Mac; they land in e2e/__screenshots__.
#
# The docs app: if nothing answers on E2E_PORT (default 4000), the script starts
# `mix phx.server` in docs/ (MIX_ENV=dev; MIX_BUILD_ROOT passes through) and
# stops it on exit. The container reaches it through host.docker.internal, or
# through the host network on Linux.
#
# Environment:
#   E2E_PORT               docs app port (default 4000)
#   E2E_DOCKER_PLATFORM    image platform (default linux/amd64, the CI runner's,
#                          so local screenshots match CI's)
#   E2E_DOCKER_IMAGE       image tag (default moja_ui-e2e:<playwright version>)

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
port="${E2E_PORT:-4000}"
platform="${E2E_DOCKER_PLATFORM:-linux/amd64}"

# The Playwright version pinned in e2e/package.json; the image must match it.
pw_version="$(sed -nE 's/.*"@playwright\/test": *"([0-9][^"]*)".*/\1/p' "$root/e2e/package.json")"
if [ -z "$pw_version" ]; then
  echo "e2e-docker: could not read the @playwright/test version from e2e/package.json" >&2
  exit 2
fi
image="${E2E_DOCKER_IMAGE:-moja_ui-e2e:${pw_version}}"

if ! command -v docker >/dev/null 2>&1; then
  echo "e2e-docker: docker is not installed or not on PATH" >&2
  exit 2
fi

# Build the image from e2e/package.json and the lock file only.
context="$(mktemp -d)"
server_pid=""
cleanup() {
  rm -rf "$context"
  if [ -n "$server_pid" ]; then
    # `exec` below makes this the BEAM itself; its watchers stop with it.
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

cp "$root/e2e/Dockerfile" "$root/e2e/package.json" "$root/e2e/package-lock.json" "$context/"
echo "e2e-docker: building $image ($platform)"
docker build --quiet --platform "$platform" \
  --build-arg "PLAYWRIGHT_VERSION=$pw_version" \
  -t "$image" "$context" >/dev/null

up() { curl -fsS -o /dev/null "http://127.0.0.1:${port}/"; }

if up; then
  echo "e2e-docker: using the docs app already on port $port"
else
  echo "e2e-docker: starting the docs app on port $port"
  log="$context/phx.log"
  (
    cd "$root/docs"
    PORT="$port" MIX_ENV=dev exec mix phx.server
  ) >"$log" 2>&1 &
  server_pid=$!
  for _ in $(seq 1 180); do
    up && break
    if ! kill -0 "$server_pid" 2>/dev/null; then
      echo "e2e-docker: the docs app stopped:" >&2
      cat "$log" >&2
      exit 1
    fi
    sleep 1
  done
  up || { echo "e2e-docker: the docs app did not answer on port $port" >&2; cat "$log" >&2; exit 1; }
fi

if [ "$(uname -s)" = "Linux" ]; then
  network=(--network host)
  docs_url="http://127.0.0.1:${port}"
else
  # Docker Desktop and Kiri both route host.docker.internal to the Mac's loopback.
  network=()
  docs_url="http://host.docker.internal:${port}"
fi

# The suite is mounted; its node_modules is masked by an empty volume so the
# packages come from the image (Linux builds), never from the host.
status=0
docker run --rm --init --ipc=host \
  --platform "$platform" \
  ${network[@]+"${network[@]}"} \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e E2E_DOCS_URL="$docs_url" \
  -e E2E_REPO_ROOT=/opt/repo \
  -e CI="${CI:-}" \
  -v "$root:/opt/repo:ro" \
  -v "$root/e2e:/opt/e2e/suite" \
  -v /opt/e2e/suite/node_modules \
  "$image" test "$@" || status=$?

exit "$status"
