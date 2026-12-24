#!/usr/bin/env bash
# The preset check: a theme from the builder, in a fresh Phoenix app.
#
#   bash scripts/theme-check.sh
#
# In a temporary directory it makes a new app and
#
#   1. runs `mix moja_ui.init --preset A`, adds a button and builds the app;
#   2. does what the task printed for the fonts: runs the `curl` lines (needs the
#      network) and puts the @font-face rules into app.css;
#   3. serves a page (port THEME_PORT, default 4210) and reads from Chromium what a
#      heading and a button really look like;
#   4. edits one token by hand, runs `mix moja_ui.theme B --yes`, builds again, and
#      reads the page again: B is there, the edit too; then `--replace-edits`.
#
# Exit status 0 means every step passed. THEME_KEEP=1 keeps the directory.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
port="${THEME_PORT:-4210}"
work="$(mktemp -d "${TMPDIR:-/tmp}/moja_ui_theme.XXXXXX")"
app="$work/theme_app"
server=""

say() { printf '\n==> %s\n' "$*"; }
fail() { printf '\ntheme-check: FAILED: %s\n' "$*" >&2; exit 1; }
cleanup() {
  status=$?
  [ -z "$server" ] || kill "$server" 2>/dev/null || true
  if [ "${THEME_KEEP:-}" = 1 ]; then echo "kept $work"; else rm -rf "$work"; fi
  exit "$status"
}
trap cleanup EXIT INT TERM

unset MIX_BUILD_ROOT MIX_TEST_PARTITION

say "a new app"
(cd "$work" && mix phx.new theme_app --no-ecto --no-mailer --no-dashboard --no-install >/dev/null)
cd "$app"
MOJA_ROOT="$root" perl -0pi -e 's/(defp deps do\n\s*\[\n)/$1      {:moja_ui, path: "$ENV{MOJA_ROOT}"},\n/' mix.exs
mkdir -p deps && ln -s "$root" deps/moja_ui
mix deps.get >/dev/null

# Presets are made by the package itself, so this check never holds an old code.
preset() {
  mix run --no-start -e "
    theme = struct!(MojaUI.Theme, $1)
    [] = MojaUI.Theme.Contrast.failures(theme)
    IO.puts(\"CODE=\" <> MojaUI.Theme.encode(theme))" | sed -n 's/^CODE=//p'
}
say "two presets"
a="$(preset 'style: "sharp", accent: "teal", base: "stone", heading: "lora", font: "inter"')"
b="$(preset 'style: "round", accent: "violet", menu: "inverted"')"
[ -n "$a" ] && [ -n "$b" ] || fail "no codes"
echo "   A $a   B $b"

say "mix moja_ui.init --preset $a"
mix moja_ui.init --preset "$a" --yes | tee "$work/init.log"
mix moja_ui.add button --yes >/dev/null
! mix moja_ui.init --preset "$b" --yes >/dev/null 2>&1 || fail "init changed a theme file that was there"

say "the fonts, as printed"
sed -n '/^ *mkdir -p priv\/static\/fonts/,/^ *2\. Add to/p' "$work/init.log" | sed '$d' >"$work/fonts.sh"
bash -e "$work/fonts.sh" 2>/dev/null || fail "the font commands do not run"
for f in lora-latin lora-latin-ext inter-latin inter-latin-ext; do
  [ "$(head -c 4 "priv/static/fonts/$f.woff2")" = wOF2 ] || fail "$f.woff2 is no font"
  cmp "priv/static/fonts/$f.woff2" "$root/docs/priv/static/fonts/$f.woff2" ||
    fail "$f.woff2 is not the file the builder shows"
done
# The rules go after the last import, as the task says.
sed -n '/2\. Add to assets/,/3\. `static_paths`/p' "$work/init.log" | sed '1d;$d' >"$work/faces.css"
FACES="$(cat "$work/faces.css")" perl -0pi -e 's/(.*\@import[^\n]*\n)/$1$ENV{FACES}\n/s' assets/css/app.css

mkdir -p lib/theme_app_web/live
cat >lib/theme_app_web/live/theme_live.ex <<'EX'
defmodule ThemeAppWeb.ThemeLive do
  use Phoenix.LiveView
  import ThemeAppWeb.Components.UI.Button

  def render(assigns) do
    ~H"""
    <h1 id="title">Habari</h1>
    <p id="text">Karibu</p>
    <.button id="button">Hifadhi</.button>
    """
  end
end
EX
perl -0pi -e 's/^(\s*get "\/", PageController, :home\n)/$1    live "\/theme", ThemeLive\n/m' lib/theme_app_web/router.ex
mix assets.setup >/dev/null
if [ "$(uname -s)" = Darwin ]; then
  for bin in _build/tailwind-* _build/esbuild-*; do [ -f "$bin" ] && codesign --force -s - "$bin" 2>/dev/null; done
fi

say "build and serve"
mix compile --warnings-as-errors
mix assets.build
PORT="$port" mix phx.server >"$work/server.log" 2>&1 &
server=$!

cat >"$work/look.mjs" <<'JS'
const [, , root, port] = process.argv;
const { chromium } = await import(`${root}/e2e/node_modules/@playwright/test/index.mjs`);
const browser = await chromium.launch();
const page = await browser.newPage();
for (let i = 0; ; i++)
  try {
    await page.goto(`http://localhost:${port}/theme`);
    break;
  } catch (e) {
    if (i > 60) throw e;
    await new Promise((ok) => setTimeout(ok, 500));
  }
await page.evaluate(() => document.fonts.ready);
console.log(
  await page.evaluate(() => {
    const css = (id) => getComputedStyle(document.getElementById(id));
    const used = [...document.fonts].filter((f) => f.status === "loaded").map((f) => f.family.replaceAll('"', ""));
    const probe = document.createElement("i");
    probe.style.color = "var(--primary)";
    document.body.append(probe);
    return [
      `heading=${css("title").fontFamily.split(",")[0]}`,
      `text=${css("text").fontFamily.split(",")[0]}`,
      `radius=${css("button").borderTopLeftRadius}`,
      `primary=${css("button").backgroundColor === getComputedStyle(probe).color}`,
      `background=${css("button").backgroundColor}`,
      `loaded=${[...new Set(used)].sort().join("+")}`,
    ].join("\n");
  }),
);
await browser.close();
JS
look() { node "$work/look.mjs" "$root" "$port" | tee "$work/look.log"; }
expect() { grep -qF "$1" "$work/look.log" || fail "expected $1"; }

say "what the browser shows with A"
look
expect 'heading=Lora'
expect 'text=Inter'
expect 'radius=0px'
expect 'primary=true'
expect 'loaded=Inter+Lora'
teal="$(sed -n 's/^background=//p' "$work/look.log")"

say "an edit by hand, then mix moja_ui.theme $b"
perl -pi -e 's/^(\s*--radius:).*;/$1 3px;/' assets/css/moja_ui.css
cp assets/css/moja_ui.css "$work/before.css"
mix moja_ui.theme "$b" --dry-run >"$work/dry.log"
cmp assets/css/moja_ui.css "$work/before.css" || fail "--dry-run wrote"
mix moja_ui.theme "$b" --yes | tee "$work/theme.log"
grep -qF -- '--radius: 3px' "$work/theme.log" || fail "the edit was not named"
grep -qF -- '--radius: 3px;' assets/css/moja_ui.css || fail "the edit was lost"
mix assets.build >/dev/null
look
expect 'primary=true'
violet="$(sed -n 's/^background=//p' "$work/look.log")"
[ "$teal" != "$violet" ] || fail "the colour did not change"
expect 'radius=2.4px'

say "mix moja_ui.theme $b --replace-edits"
mix moja_ui.theme "$b" --replace-edits --yes
mix assets.build >/dev/null
look
! grep -qF 'radius=2.4px' "$work/look.log" || fail "the edit is still there"

say "the theme check passed"
