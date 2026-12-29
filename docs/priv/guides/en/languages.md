# Languages

Every word a component says by itself goes through Gettext: "Close", "Loading", "Page 2 of 5", and what only a screen reader hears. mojaui ships them in English and Kiswahili. Other languages are yours to add.

## Where the texts are

`mix moja_ui.add` puts them in your app, in a domain of their own:

```text
priv/gettext/en/LC_MESSAGES/moja_ui.po
priv/gettext/sw/LC_MESSAGES/moja_ui.po
```

They are your files. If you prefer "Dismiss" to "Close", write it there:

```po
msgid "Close"
msgstr "Dismiss"
```

A text you already have is never changed by a later `add` or `update`.

## Kiswahili

Create the folder first, then add components. If you added them before, run the command again with the same names:

```sh
mkdir -p priv/gettext/sw/LC_MESSAGES
mix moja_ui.add button dialog select
```

The Kiswahili texts come with them.

## Another language

For French, for example, make the folder and let Gettext collect the texts:

```sh
mkdir -p priv/gettext/fr/LC_MESSAGES
mix gettext.extract --merge
```

`moja_ui.po` now has every text of the components you installed, empty, ready to translate. `mix moja_ui.doctor` lists the ones still missing:

```text
Translations:
  warning: fr: 43 messages to translate in priv/gettext/fr/LC_MESSAGES/moja_ui.po: ...
```

An empty text shows in English, so you can ship before all is done.

For Kiswahili use `mix moja_ui.add` before `mix gettext.extract --merge`. An empty text that is already in the file counts as yours, and `add` will not fill it.

## Choose the language of a request

Phoenix does not do this for you. A small plug and an `on_mount` cover both halves of a LiveView page:

```elixir
defmodule MyAppWeb.Locale do
  import Plug.Conn

  @locales Gettext.known_locales(MyAppWeb.Gettext)

  def init(opts), do: opts

  def call(conn, _opts) do
    asked = conn.params["locale"] || get_session(conn, "locale")
    locale = if asked in @locales, do: asked, else: "en"
    Gettext.put_locale(MyAppWeb.Gettext, locale)

    conn
    |> put_session("locale", locale)
    |> assign(:locale, locale)
  end

  def on_mount(:default, _params, session, socket) do
    locale = session["locale"] || "en"
    Gettext.put_locale(MyAppWeb.Gettext, locale)
    {:cont, Phoenix.Component.assign(socket, :locale, locale)}
  end
end
```

In the router, the plug goes into the `:browser` pipeline after `:fetch_session`, and the hook on the live session:

```elixir
pipeline :browser do
  plug :accepts, ["html"]
  plug :fetch_session
  plug MyAppWeb.Locale
  # ...
end

live_session :default, on_mount: MyAppWeb.Locale do
  live "/orders", OrderLive.Index
end
```

And say it in `root.html.heex`, so that browsers and screen readers know:

```heex
<html lang={assigns[:locale] || "en"}>
```

A link to `?locale=sw` now changes the language, and the choice stays in the session. A plain link does this, not `navigate`, because the plug has to run.

## Your own texts

What you pass in is shown as it is. Translate it on the way:

```heex
<.button>{gettext("Save")}</.button>
<.data_table id="orders" label={gettext("Orders")} rows={@orders}>
  <:col :let={o} label={gettext("Customer")}>{o.customer}</:col>
</.data_table>
```

Errors of a form come from the domain `errors`, as in any Phoenix app.

## Without Gettext

An app in one language can do without. `mix moja_ui.init --no-gettext` writes `no_gettext.ex` beside the components, and they take their English texts from it. `init` does this by itself when it finds no Gettext backend.

To change to Gettext later, set `"gettext"` in `moja_ui.json` to your backend, such as `"MyAppWeb.Gettext"`, and add the components again with `--force`. This overwrites your edits, so commit first and take them back from the difference.

## Right to left

Direction is a matter of its own: [Right to left](/docs/rtl).
