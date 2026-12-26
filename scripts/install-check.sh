#!/usr/bin/env bash
# The fresh-install check (plan 8.4, the Phase 1 gate of plan 12).
#
#   bash scripts/install-check.sh [--all]
#
# With --all (or INSTALL_ALL=1) every component of the registry is installed with
# `mix moja_ui.add --all`, after the six above, and a second page, /all
# (scripts/install-fixture/all_live.ex: a toolbar with a "more filters" window above
# a data table whose rows open), is tested by e2e/install/all.spec.ts. The bundle
# size with every widget is printed. Every example of the registry is copied into the
# app too, on the installed components (scripts/install-fixture/copy_examples.sh), and
# the docs app's browser tests run against them, so every component is opened and used
# in the fresh app, in English and Kiswahili. INSTALL_SUITE_ENGINES names the engines
# for that run (default: chromium; "none" leaves it out, which is not a full pass).
#
# In a temporary directory it makes a new Phoenix app, installs MojaUI from
# this checkout the way a host would, and proves the six slice components work
# there:
#
#    1. mix phx.new slice_app --no-ecto --no-mailer --no-dashboard
#    2. {:moja_ui, path: "<this repository>"} in mix.exs, deps/moja_ui linked
#       to it (esbuild finds `moja_ui/<widget>` by folder name), mix deps.get
#    3. mix moja_ui.init --yes
#    4. mix moja_ui.add button input select dropdown-menu dialog tooltip --yes;
#       a new app has only `en`, so add must print the hint naming
#       priv/gettext/sw; the script then creates that folder, as the hint says,
#       and runs add again, which merges the Kiswahili text
#    5. the `use <Namespace>` line and the CoreComponents `except:` line that
#       init printed go into html_helpers (the script fails if init did not
#       print them)
#    6. scripts/install-fixture/slice_live.ex and its route
#    7. with no `node` on PATH: mix compile --warnings-as-errors,
#       mix assets.build, mix test
#    8. the six component sizes
#    9. the app on port 4200 (still without node), and e2e/install/install.spec.ts
#       against it in Chromium, WebKit and Firefox (Node is allowed again here)
#
# Exit status 0 means every step passed.
#
# Environment:
#   INSTALL_PORT       the app's port (default 4200)
#   INSTALL_ENGINES    the engines run on this machine (default: chromium webkit
#                      firefox on Linux; chromium webkit on macOS, with Firefox
#                      in the Playwright container, see INSTALL_FIREFOX)
#   INSTALL_FIREFOX    macOS only: docker (default) runs Firefox in the
#                      Playwright container of scripts/e2e-docker.sh; native
#                      runs it on the Mac; skip leaves it out (the run then
#                      says so and is not a full pass)
#   INSTALL_DOCKER_PLATFORM  the container image platform (default linux/amd64,
#                      as in scripts/e2e-docker.sh); linux/arm64 runs natively
#                      on Apple silicon
#   INSTALL_DOCKER_IMAGE  the image tag (default moja_ui-e2e:<playwright
#                      version>); give another platform its own tag, so it does
#                      not replace the shared amd64 image
#   INSTALL_KEEP=1     keep the temporary directory (its path is printed)
#   INSTALL_NO_BROWSER=1  stop after the build and the sizes (no server, no
#                      Playwright)

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
all="${INSTALL_ALL:-}"
for arg in "$@"; do
  case "$arg" in
    --all) all=1 ;;
    *) printf 'install-check: unknown argument %s\n' "$arg" >&2; exit 2 ;;
  esac
done
export INSTALL_ALL="$all"
port="${INSTALL_PORT:-4200}"
os="$(uname -s)"
# As a host would type them: `add` takes `dropdown-menu` for `dropdown_menu`.
components=(button input select dropdown-menu dialog tooltip)

say() { printf '\n==> %s\n' "$*"; }
fail() { printf '\ninstall-check: FAILED: %s\n' "$*" >&2; exit 1; }

tmp="${TMPDIR:-/tmp}"
work="$(mktemp -d "${tmp%/}/moja_ui_install.XXXXXX")"
app="$work/slice_app"
server_pid=""

cleanup() {
  status=$?
  if [ -n "$server_pid" ]; then
    # `exec` below makes this the BEAM itself; its watchers stop with it.
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  if [ "${INSTALL_KEEP:-}" = "1" ]; then
    echo "install-check: kept $work"
  else
    rm -rf "$work"
  fi
  exit "$status"
}
trap cleanup EXIT INT TERM

command -v mix >/dev/null || fail "mix is not on PATH"
case "$(mix archive 2>/dev/null)" in
  *phx_new*) ;;
  *) fail "the phx_new archive is not installed (mix archive.install hex phx_new)" ;;
esac

# A PATH with no node: every PATH directory that holds `node` is replaced by a
# directory of links to everything in it except the JavaScript runtimes and
# package managers (Homebrew keeps node and elixir in one folder).
no_node_path() {
  local dirs dir shadow name i=0 out=()
  IFS=: read -ra dirs <<<"$PATH"
  for dir in "${dirs[@]}"; do
    [ -d "$dir" ] || continue
    if [ -e "$dir/node" ] || [ -e "$dir/nodejs" ]; then
      shadow="$work/no-node-path/$i"
      i=$((i + 1))
      mkdir -p "$shadow"
      for f in "$dir"/*; do
        name="$(basename "$f")"
        case "$name" in
          node | nodejs | npm | npx | pnpm | pnpx | yarn | corepack | bun | bunx | deno) continue ;;
        esac
        ln -s "$f" "$shadow/$name"
      done
      out+=("$shadow")
    else
      out+=("$dir")
    fi
  done
  (
    IFS=:
    echo "${out[*]}"
  )
}

# ---------------------------------------------------------------------------
say "1. mix phx.new slice_app (in $work)"
(cd "$work" && mix phx.new slice_app --no-ecto --no-mailer --no-dashboard --no-install >/dev/null)
cd "$app"

say "2. {:moja_ui, path: \"$root\"}, deps/moja_ui, mix deps.get"
MOJA_ROOT="$root" perl -0pi -e 's/(defp deps do\n\s*\[\n)/$1      {:moja_ui, path: "$ENV{MOJA_ROOT}"},\n/' mix.exs
grep -q '{:moja_ui, path:' mix.exs || fail "could not add the moja_ui dependency to mix.exs"
mkdir -p deps
ln -s "$root" deps/moja_ui
mix deps.get >/dev/null

say "3. mix moja_ui.init --yes"
mix moja_ui.init --yes | tee "$work/init.log"

say "4. mix moja_ui.add ${components[*]} --yes"
mix moja_ui.add "${components[@]}" --yes | tee "$work/add.log"

# A new app has only `en`. `add` merges the components' text into the locales
# the host has, and names the folder of each locale it could not fill. The host
# takes Kiswahili by creating that folder and running add again.
[ ! -d priv/gettext/sw ] || fail "the new app already has priv/gettext/sw"
grep -q 'create priv/gettext/sw/LC_MESSAGES' "$work/add.log" ||
  fail "add did not name priv/gettext/sw for the components' Kiswahili text"
say "4b. priv/gettext/sw/LC_MESSAGES, as add said, and add again"
mkdir -p priv/gettext/sw/LC_MESSAGES
mix moja_ui.add "${components[@]}" --yes >/dev/null
grep -q 'msgstr "Funga"' priv/gettext/sw/LC_MESSAGES/moja_ui.po ||
  fail "the second add did not merge the Kiswahili text into priv/gettext/sw"

if [ -n "$all" ]; then
  say "4c. mix moja_ui.add --all --yes"
  mix moja_ui.add --all --yes | tee "$work/add-all.log"
  mix moja_ui.add --all --yes >/dev/null
fi

say "5. html_helpers: the lines init printed"
use_line="$(sed -nE 's/^[[:space:]]+(use [A-Z][A-Za-z0-9_.]*\.Components\.UI)[[:space:]]*$/\1/p' "$work/init.log" | head -n 1)"
except_line="$(sed -nE 's/^[[:space:]]+(import [A-Z][A-Za-z0-9_.]*\.CoreComponents, except: \[.*\])[[:space:]]*$/\1/p' "$work/init.log" | head -n 1)"
[ -n "$use_line" ] || fail "init did not print the 'use <Namespace>' line for html_helpers"
[ -n "$except_line" ] || fail "init did not print the CoreComponents 'except:' line"
echo "   $except_line"
echo "   $use_line"
EXCEPT="$except_line" USE="$use_line" perl -0pi -e \
  's/^(\s*)import SliceAppWeb\.CoreComponents\n/$1$ENV{EXCEPT}\n$1$ENV{USE}\n/m' \
  lib/slice_app_web.ex
grep -qF "$use_line" lib/slice_app_web.ex || fail "could not patch html_helpers in lib/slice_app_web.ex"

say "6. the slice page and its route"
mkdir -p lib/slice_app_web/live
cp "$root/scripts/install-fixture/slice_live.ex" lib/slice_app_web/live/slice_live.ex
ROUTE="$(cat "$root/scripts/install-fixture/router_line.txt")" perl -0pi -e \
  's/^(\s*get "\/", PageController, :home\n)/$1$ENV{ROUTE}\n/m' lib/slice_app_web/router.ex
grep -q 'SliceLive' lib/slice_app_web/router.ex || fail "could not add the /slice route"

if [ -n "$all" ]; then
  say "6b. the /all page and its route"
  cp "$root/scripts/install-fixture/all_live.ex" lib/slice_app_web/live/all_live.ex
  perl -0pi -e 's/^(\s*live "\/slice", SliceLive\n)/$1    live "\/all", AllLive\n/m' lib/slice_app_web/router.ex
  grep -q 'AllLive' lib/slice_app_web/router.ex || fail "could not add the /all route"

  say "6c. every example, on the installed components"
  if [ ! -d "$root/docs/assets/node_modules/echarts" ]; then
    (cd "$root/docs/assets" && npm ci --no-audit --no-fund >/dev/null)
  fi
  bash "$root/scripts/install-fixture/copy_examples.sh" "$root" "$app" || fail "could not copy the examples"
  echo "   $(find lib/slice_app_web/examples -name '*.ex' | wc -l | tr -d ' ') examples"
fi

# The Tailwind and esbuild binaries (no node needed to fetch them). macOS
# refuses to run them unsigned on some set-ups: sign them ad hoc.
mix assets.setup >/dev/null
if [ "$os" = "Darwin" ]; then
  for bin in _build/tailwind-* _build/esbuild-*; do
    [ -f "$bin" ] && codesign --force -s - "$bin" 2>/dev/null
  done
fi

# ---------------------------------------------------------------------------
say "7. without node: compile --warnings-as-errors, assets.build, test"
NO_NODE_PATH="$(no_node_path)"
if PATH="$NO_NODE_PATH" command -v node >/dev/null 2>&1; then
  fail "node is still on the reduced PATH: $(PATH="$NO_NODE_PATH" command -v node)"
fi
echo "   node on PATH: none"
PATH="$NO_NODE_PATH" mix compile --warnings-as-errors ||
  fail "mix compile --warnings-as-errors"
PATH="$NO_NODE_PATH" mix assets.build || fail "mix assets.build"
PATH="$NO_NODE_PATH" mix test || fail "mix test"

# ---------------------------------------------------------------------------
say "8. component sizes"
# Elixir's own JSON module (1.18+) reads the registry, so no node is needed.
PATH="$NO_NODE_PATH" ROOT="$root" APP="$app" COMPONENTS="${components[*]}" elixir -e '
  root = System.fetch_env!("ROOT")
  app = System.fetch_env!("APP")
  manifest = JSON.decode!(File.read!(Path.join(root, "priv/static/moja_ui/manifest.json")))
  installed = JSON.decode!(File.read!(Path.join(app, "moja_ui.json")))
  ui_path = installed["path"]

  IO.puts(String.pad_trailing("component", 15) <> String.pad_trailing("class", 7) <>
    String.pad_leading("copied .ex", 12) <> String.pad_leading("widget JS (gz)", 18))

  for name <- String.split(System.fetch_env!("COMPONENTS")) do
    part = JSON.decode!(File.read!(Path.join(root, "priv/registry/components/#{String.replace(name, "-", "_")}.json")))
    file = Path.join([app, ui_path, String.replace(name, "-", "_") <> ".ex"])
    bytes = File.stat!(file).size

    js =
      case part["js"] do
        [] -> "none"
        widgets -> Enum.map_join(widgets, " + ", &"#{&1} #{manifest["widgets"][&1]["gz_kb"]} kB")
      end

    IO.puts(String.pad_trailing(name, 15) <> String.pad_trailing(part["class"], 7) <>
      String.pad_leading("#{Float.round(bytes / 1024, 1)} kB", 12) <> String.pad_leading(js, 18))
  end

  app_js = Path.join(app, "priv/static/assets/js/app.js")
  gz = app_js |> File.read!() |> :zlib.gzip() |> byte_size()
  IO.puts("\nthe host bundle (LiveView, the installed widgets; with --all also the examples): priv/static/assets/js/app.js " <>
    "#{Float.round(File.stat!(app_js).size / 1024, 1)} kB, #{Float.round(gz / 1024, 1)} kB gzipped")
'

if [ -n "$all" ]; then
  say "8b. the sizes with every component"
  ROOT="$root" APP="$app" elixir -e '
    root = System.fetch_env!("ROOT")
    app = System.fetch_env!("APP")
    manifest = JSON.decode!(File.read!(Path.join(root, "priv/static/moja_ui/manifest.json")))
    installed = JSON.decode!(File.read!(Path.join(app, "moja_ui.json")))
    ui = Path.join(app, installed["path"])
    ex = ui |> File.ls!() |> Enum.filter(&String.ends_with?(&1, ".ex"))
    IO.puts("components copied: #{length(ex)}")
    dist = Path.join(root, "priv/static/moja_ui")
    files = dist |> File.ls!() |> Enum.filter(&String.ends_with?(&1, ".js"))
    total = files |> Enum.map(&(Path.join(dist, &1) |> File.read!() |> :zlib.gzip() |> byte_size())) |> Enum.sum()
    IO.puts("widgets: #{map_size(manifest["widgets"])}; every widget and shared chunk, once: #{length(files)} files, #{Float.round(total / 1024, 1)} kB gzipped")
    app_js = Path.join(app, "priv/static/assets/js/app.js")
    gz = app_js |> File.read!() |> :zlib.gzip() |> byte_size()
    IO.puts("host bundle with every widget and the examples (ECharts is a file of its own): priv/static/assets/js/app.js #{Float.round(File.stat!(app_js).size / 1024, 1)} kB, #{Float.round(gz / 1024, 1)} kB gzipped")
  '
fi

if [ "${INSTALL_NO_BROWSER:-}" = "1" ]; then
  say "INSTALL_NO_BROWSER=1: no server, no browser tests"
  exit 0
fi

# ---------------------------------------------------------------------------
say "9. the app on port $port (no node), then install.spec.ts"
up() { curl -fsS -o /dev/null "http://127.0.0.1:${port}/slice"; }
if curl -fsS -o /dev/null "http://127.0.0.1:${port}/" 2>/dev/null; then
  fail "something already answers on port $port"
fi
# In development Phoenix looks for changed files at every request, one request at a
# time: up to seconds for each page on a busy machine, and the tests give up. Nothing
# changes here from now on, so the check is turned off and the app compiled again
# first. Everything before this step ran with the config `mix phx.new` wrote.
grep -q 'code_reloader: true' "$app/config/dev.exs" || fail "config/dev.exs has no code_reloader: true"
sed 's/code_reloader: true/code_reloader: false/' "$app/config/dev.exs" >"$work/dev.exs"
cp "$work/dev.exs" "$app/config/dev.exs"
(
  cd "$app"
  PATH="$NO_NODE_PATH" MIX_ENV=dev mix compile --warnings-as-errors >"$work/compile-server.log" 2>&1
) || { cat "$work/compile-server.log" >&2; fail "compile without the code reloader"; }
(
  PATH="$NO_NODE_PATH" PORT="$port" MIX_ENV=dev exec mix phx.server
) >"$work/server.log" 2>&1 &
server_pid=$!
for _ in $(seq 1 120); do
  up 2>/dev/null && break
  kill -0 "$server_pid" 2>/dev/null || { cat "$work/server.log" >&2; fail "the app stopped"; }
  sleep 1
done
up || { cat "$work/server.log" >&2; fail "the app did not answer on port $port"; }

e2e="$root/e2e"
if [ ! -x "$e2e/node_modules/.bin/playwright" ]; then
  (cd "$e2e" && npm ci --no-audit --no-fund >/dev/null)
fi

# The docs suite's playwright.config.ts runs tests/ against the docs app; this
# config runs e2e/install against the slice app. It imports nothing, so the
# same file works on this machine and in the container.
mkdir -p "$work/pw"
cat >"$work/pw/playwright.config.mjs" <<'EOF'
const desktop = { viewport: { width: 1280, height: 720 } };
export default {
  testDir: process.env.INSTALL_TEST_DIR,
  outputDir: process.env.INSTALL_OUTPUT_DIR,
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  reporter: "list",
  use: { baseURL: process.env.INSTALL_BASE_URL, trace: "retain-on-failure" },
  projects: [
    { name: "chromium", use: { ...desktop, browserName: "chromium" } },
    { name: "webkit", use: { ...desktop, browserName: "webkit" } },
    { name: "firefox", use: { ...desktop, browserName: "firefox" } },
  ],
};
EOF

if [ -n "${INSTALL_ENGINES:-}" ]; then
  read -ra engines <<<"$INSTALL_ENGINES"
elif [ "$os" = "Darwin" ] && [ "${INSTALL_FIREFOX:-docker}" != "native" ]; then
  engines=(chromium webkit)
else
  engines=(chromium webkit firefox)
fi

projects=()
for engine in "${engines[@]}"; do projects+=("--project=$engine"); done
(
  cd "$e2e"
  INSTALL_TEST_DIR="$e2e/install" \
    INSTALL_OUTPUT_DIR="$work/pw/results" \
    INSTALL_BASE_URL="http://127.0.0.1:${port}" \
    ./node_modules/.bin/playwright test -c "$work/pw/playwright.config.mjs" "${projects[@]}"
) || fail "install.spec.ts (${engines[*]})"

# The docs app's own browser tests against the examples in the fresh app. The
# tests tagged @docs, and the files left out, are about pages only the docs app
# has.
if [ -n "$all" ] && [ "${INSTALL_SUITE_ENGINES:-chromium}" != "none" ]; then
  read -ra suite <<<"${INSTALL_SUITE_ENGINES:-chromium}"
  projects=()
  for engine in "${suite[@]}"; do projects+=("--project=$engine"); done
  say "10. the docs app's browser tests against the installed components (${suite[*]})"
  (
    cd "$e2e"
    E2E_DOCS_URL="http://127.0.0.1:${port}" E2E_INSTALLED=1 \
      ./node_modules/.bin/playwright test "${projects[@]}" \
      --workers="${INSTALL_WORKERS:-4}" --output="$work/pw/suite"
  ) || fail "the docs app's browser tests against the installed components (${suite[*]})"
fi

if [ "$os" = "Darwin" ] && [ -z "${INSTALL_ENGINES:-}" ]; then
  case "${INSTALL_FIREFOX:-docker}" in
    native) ;;
    skip)
      say "Firefox skipped (INSTALL_FIREFOX=skip): this is not a full pass"
      ;;
    docker)
      say "Firefox, in the Playwright container (as scripts/e2e-docker.sh)"
      command -v docker >/dev/null 2>&1 ||
        fail "docker is not on PATH; run with INSTALL_FIREFOX=native or INSTALL_FIREFOX=skip"
      platform="${INSTALL_DOCKER_PLATFORM:-linux/amd64}"
      pw_version="$(sed -nE 's/.*"@playwright\/test": *"([0-9][^"]*)".*/\1/p' "$e2e/package.json")"
      image="${INSTALL_DOCKER_IMAGE:-moja_ui-e2e:${pw_version}}"
      context="$work/docker"
      mkdir -p "$context"
      cp "$e2e/Dockerfile" "$e2e/package.json" "$e2e/package-lock.json" "$context/"
      docker build --quiet --platform "$platform" \
        --build-arg "PLAYWRIGHT_VERSION=$pw_version" -t "$image" "$context" >/dev/null
      # Docker Desktop and Kiri route host.docker.internal to the Mac's
      # loopback, where the app listens.
      docker run --rm --init --ipc=host --platform "$platform" \
        --user "$(id -u):$(id -g)" -e HOME=/tmp -e CI="${CI:-}" \
        -e INSTALL_ALL="$all" \
        -e INSTALL_TEST_DIR=/opt/e2e/suite/install \
        -e INSTALL_OUTPUT_DIR=/tmp/results \
        -e INSTALL_BASE_URL="http://host.docker.internal:${port}" \
        -v "$e2e:/opt/e2e/suite" \
        -v /opt/e2e/suite/node_modules \
        -v "$work/pw:/opt/e2e/config:ro" \
        "$image" test -c /opt/e2e/config/playwright.config.mjs --project=firefox ||
        fail "install.spec.ts (firefox, in the container)"
      ;;
    *) fail "INSTALL_FIREFOX must be docker, native or skip" ;;
  esac
fi

say "install-check: passed"
