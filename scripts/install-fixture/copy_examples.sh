#!/usr/bin/env bash
# Copies every registry example into the fresh app of scripts/install-check.sh
# and points it at the components installed there:
#
#   bash copy_examples.sh <this repository> <the app>
set -euo pipefail
root="$1"
app="$2"
web="$app/lib/slice_app_web"

point() {
  sed -e 's/MojaUI\.Components\./SliceAppWeb.Components.UI./g' \
    -e 's/MojaUI\.Examples\./SliceAppWeb.Examples./g' \
    -e 's/MojaUI\.Host\.Gettext/SliceAppWeb.Gettext/g' \
    -e 's/MojaUIDocsWeb\.ComponentLive/:none/g' \
    -e 's/&MojaUIDocs\.Highlight\.lines\/2/nil/g' \
    -e 's/MojaUIDocs\.Example/SliceAppWeb.Example/g'
}

mkdir -p "$web/live"
point <"$root/docs/lib/moja_ui_docs/example.ex" >"$web/example.ex"
for file in "$root"/priv/registry/examples/*/*.ex; do
  component="$(basename "$(dirname "$file")")"
  mkdir -p "$web/examples/$component"
  point <"$file" >"$web/examples/$component/$(basename "$file")"
done
cp "$root/scripts/install-fixture/examples_live.ex" "$web/live/examples_live.ex"
cp "$root/docs/lib/moja_ui_docs_web/components/layouts/example_root.html.heex" "$web/components/layouts/"

for locale in en sw; do
  cp "$root/priv/registry/gettext/$locale/LC_MESSAGES/examples.po" \
    "$app/priv/gettext/$locale/LC_MESSAGES/examples.po"
done

# Ecto's own messages, which a host translates; the form examples show them.
for locale in en sw; do
  cp "$root/priv/registry/gettext/$locale/LC_MESSAGES/errors.po" \
    "$app/priv/gettext/$locale/LC_MESSAGES/errors.po"
done

# The browser tests count the events on the socket. On a busy machine LiveView
# may fall back to long polling, which has none.
perl -ni -e 'print unless /longPollFallbackMs/' "$app/assets/js/app.js"

# The chart component draws with ECharts, which the host brings: a file of its own,
# fetched by the first chart, as the Charts guide says.
printf 'import "%s/docs/assets/js/echarts.js"\n' "$root" >"$app/assets/js/echarts.js"
printf 'import "%s/docs/assets/js/load_echarts.js"\n' "$root" >>"$app/assets/js/app.js"
perl -pi -e 's{js/app\.js --bundle}{js/app.js js/echarts.js --bundle}' "$app/config/config.exs"
grep -q 'js/echarts.js --bundle' "$app/config/config.exs"

perl -0pi -e 's/^(\s*)live "\/all", AllLive\n/$1live "\/all", AllLive\n\n$1live_session :examples, root_layout: {SliceAppWeb.Layouts, :example_root} do\n$1  live "\/examples\/:component\/:example", ExamplesLive\n$1end\n/m' "$web/router.ex"
grep -q 'ExamplesLive' "$web/router.ex"
