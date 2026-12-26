# Installation

From an empty folder to a first screen, and the same for an app you already have.

## What you need

- Elixir 1.18 or newer.
- Phoenix LiveView 1.1 or newer. An app from `mix phx.new` 1.8 has it.
- Tailwind CSS 4, with the `tailwind` package that Phoenix sets up.
- No Node. Phoenix's own esbuild is enough. Only the optional chart library comes from npm.

## A new app

### 1. Create the app

```sh
mix phx.new my_app
cd my_app
```

### 2. Add the package

MojaUI is not on Hex yet. Until it is, take it from [GitHub](https://github.com/algolab-cloud/mojaui):

```elixir
# mix.exs
defp deps do
  [
    {:moja_ui, github: "algolab-cloud/mojaui"},
    # ...
  ]
end
```

```sh
mix deps.get
```

`mix.lock` keeps the exact version you got; `mix deps.update moja_ui` fetches a newer one.

To work on MojaUI itself, use `{:moja_ui, path: "../moja_ui"}` and link it once with `ln -s ../../moja_ui deps/moja_ui`. esbuild looks for packages in `deps/`, and a path dependency is not there. Without the link the build stops with `Could not resolve "moja_ui/dialog"`.

### 3. Set it up

```sh
mix moja_ui.init
```

It lists the files it will write and asks before it does. To only look, run `mix moja_ui.init --dry-run`.

### 4. Two lines by hand

`init` never edits your web module. It prints what to put in `html_helpers` in `lib/my_app_web.ex`:

```elixir
import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1, table: 1]
use MyAppWeb.Components.UI
```

Phoenix's `CoreComponents` has a `button`, `icon`, `input` and `table` of its own. The `except:` leaves those names to MojaUI, and the rest of `CoreComponents` works as before.

### 5. Add components

```sh
mix moja_ui.add button card field input
```

A component brings the ones it needs, so `label` comes with `field`. They land in `lib/my_app_web/components/ui/` and are imported everywhere you `use MyAppWeb, :live_view` or `:html`.

### 6. Use them

```elixir
defmodule MyAppWeb.HelloLive do
  use MyAppWeb, :live_view

  def mount(_params, _session, socket), do: {:ok, assign(socket, :name, nil)}

  def handle_event("greet", %{"name" => name}, socket),
    do: {:noreply, assign(socket, :name, name)}

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.card class="mx-auto max-w-sm">
        <.card_header>
          <.card_title>Hello</.card_title>
          <.card_description>Your first MojaUI screen.</.card_description>
        </.card_header>
        <.card_content>
          <form id="greet" phx-submit="greet" class="grid gap-4">
            <.field :let={c} id="name" name="name" value={@name} label="Your name">
              <.input {c} type="text" />
            </.field>
            <.button type="submit">Greet me</.button>
          </form>
          <p :if={@name} class="mt-4 text-sm text-muted-foreground">Welcome, {@name}.</p>
        </.card_content>
      </.card>
    </Layouts.app>
    """
  end
end
```

Give it a route in `lib/my_app_web/router.ex`, beside the page that is there:

```elixir
live "/hello", HelloLive
```

Run `mix phx.server` and open `/hello`.

## An app you already have

The steps are the same from step 2. Check these first:

- **Tailwind 4.** The theme uses `@theme inline` and `@custom-variant`, which Tailwind 3 does not know.
- **Hooks in the component files.** `mix.exs` needs `compilers: [:phoenix_live_view] ++ Mix.compilers()`, and `app.js` needs the hooks from `phoenix-colocated/my_app`. New Phoenix 1.8 apps have both.
- **The socket on the window.** Keep `window.liveSocket = liveSocket` in `app.js`. The widgets send their events through it.
- **Names that clash.** If you have components called `card` or `dialog`, exclude them as in step 4, or pick another module name with `--namespace`. A module name keeps the files apart, not the function names.

You do not have to replace everything at once. Old and new components can stand on one page.

## An umbrella

Put the dependency in the web app, `apps/my_app_web/mix.exs`, and run the commands from that folder:

```sh
cd apps/my_app_web
mix moja_ui.init
mix moja_ui.add button dialog
```

The components go to `apps/my_app_web/lib/my_app_web/components/ui/`. With a path dependency the link belongs in the umbrella's own `deps/`, and `init` prints the command for it.

## An app without Gettext

`init` sees that there is no Gettext backend and writes a small module that returns the English texts. With a backend you can ask for the same with `mix moja_ui.init --no-gettext`. See [Languages](/docs/languages).

## What init changes

| File | Change |
|---|---|
| `assets/css/moja_ui.css` | New. The theme: colours, radius and dark mode. |
| `assets/css/app.css` | One `@import` after Tailwind's. Phoenix's own dark variant becomes a comment, because MojaUI's takes its place and knows `data-theme="dark"` too. |
| `assets/js/moja_ui.js` | New. One import for each widget you install. |
| `assets/js/app.js` | One line: `import "./moja_ui"`. |
| `lib/my_app/application.ex` | `TwMerge.Cache` as the first child. It keeps merged classes in memory. |
| `lib/my_app_web/components/ui/ui.ex` | New. Imports every installed component. |
| `lib/my_app_web/components/ui/icon.ex` | New. The icons, which most components need. |
| `moja_ui.json` | New. What is installed. Commit it. |

Running `init` again changes nothing. If one of your files has no safe place for a line, `init` leaves the file alone and prints the line.

## About daisyUI

`mix phx.new` adds daisyUI. It can stay: both work on one page. To remove it, delete the three `@plugin` blocks for daisyUI in `app.css` and its line in `mix.exs`, then replace its classes in `layouts.ex` and `core_components.ex`.

## Check it

```sh
mix moja_ui.doctor
```

It says `0 errors, 0 warnings` when the copies, the imports, the theme and the translations fit together.

Next: the [Commands](/docs/cli), or change the colours in [Theming](/docs/theming).
