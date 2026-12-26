# MojaUI

MojaUI is a component library for Phoenix LiveView that follows the look of
shadcn/ui (new-york v4). Components are copied into your application, where
you own and edit them; a small package keeps the parts that must stay
upgradable, and the interactive widgets get their behaviour from UI SDK. Text
ships in English and Kiswahili.

**Status: pre-alpha.** You can install it and try it, but names and markup may
still change before the first release. It is not on Hex yet.

## Quick start

In a Phoenix 1.8 app (LiveView 1.1, Tailwind 4, the default esbuild set-up; no
Node needed), add MojaUI to `deps` in `mix.exs`:

```elixir
{:moja_ui, github: "algolab-cloud/mojaui"}
```

Then:

```sh
mix deps.get
mix moja_ui.init
mix moja_ui.add button input select dropdown_menu dialog tooltip
```

`init` writes the theme (`assets/css/moja_ui.css`), the widget imports
(`assets/js/moja_ui.js`) and `components/ui/ui.ex`, and adds one line each to
`app.css`, `app.js` and the application's children. It then prints two edits
for `html_helpers` in your web module, which you make by hand:

```elixir
import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1, table: 1]
use MyAppWeb.Components.UI
```

`add` copies each component (and the ones it needs) into
`lib/my_app_web/components/ui/`, where you own and edit it, with its English and
Kiswahili text in `priv/gettext/<locale>/LC_MESSAGES/moja_ui.po` for every
locale the app has. For Kiswahili, create `priv/gettext/sw/LC_MESSAGES/` before
running `add`.

Dark mode follows a `dark` class or `data-theme="dark"` on `<html>` (or on any
element).

`bash scripts/install-check.sh` runs all of this on a fresh `mix phx.new` app
and tests the result in Chromium, WebKit and Firefox.

Licence: MIT. See `LICENSE` and `THIRD_PARTY_NOTICES.md`.
