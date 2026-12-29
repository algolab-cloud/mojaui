# Lugha

Kila neno ambalo kijenzi kinasema chenyewe linapitia Gettext: "Close", "Loading", "Page 2 of 5", na linalosikika kwa msomaji wa skrini tu. mojaui inakuja na Kiingereza na Kiswahili. Lugha nyingine ni zako kuongeza.

## Maandishi yalipo

`mix moja_ui.add` inayaweka kwenye programu yako, katika domeni yake:

```text
priv/gettext/en/LC_MESSAGES/moja_ui.po
priv/gettext/sw/LC_MESSAGES/moja_ui.po
```

Ni faili zako. Ukipendelea "Dismiss" kuliko "Close", iandike hapo:

```po
msgid "Close"
msgstr "Dismiss"
```

Maandishi uliyonayo tayari hayabadilishwi kamwe na `add` au `update` ya baadaye.

## Kiswahili

Tengeneza folda kwanza, kisha ongeza vijenzi. Kama uliviongeza kabla, endesha amri tena kwa majina yaleyale:

```sh
mkdir -p priv/gettext/sw/LC_MESSAGES
mix moja_ui.add button dialog select
```

Maandishi ya Kiswahili yanakuja navyo.

## Lugha nyingine

Kwa Kifaransa, kwa mfano, tengeneza folda na uiache Gettext ikusanye maandishi:

```sh
mkdir -p priv/gettext/fr/LC_MESSAGES
mix gettext.extract --merge
```

Sasa `moja_ui.po` ina kila maandishi ya vijenzi ulivyosakinisha, yakiwa matupu, tayari kutafsiriwa. `mix moja_ui.doctor` inaorodhesha yanayokosekana bado:

```text
Translations:
  warning: fr: 43 messages to translate in priv/gettext/fr/LC_MESSAGES/moja_ui.po: ...
```

Maandishi matupu yanaonekana kwa Kiingereza, kwa hiyo unaweza kutoa programu kabla yote hayajakamilika.

Kwa Kiswahili tumia `mix moja_ui.add` kabla ya `mix gettext.extract --merge`. Maandishi matupu yaliyo tayari kwenye faili yanahesabiwa kuwa yako, na `add` haitayajaza.

## Chagua lugha ya ombi

Phoenix haifanyi hivi kwa ajili yako. Plug ndogo na `on_mount` vinashughulikia nusu zote mbili za ukurasa wa LiveView:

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

Kwenye router, plug inaingia kwenye pipeline ya `:browser` baada ya `:fetch_session`, na hook kwenye live session:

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

Na iseme ndani ya `root.html.heex`, ili vivinjari na wasomaji wa skrini wajue:

```heex
<html lang={assigns[:locale] || "en"}>
```

Kiungo cha `?locale=sw` sasa kinabadilisha lugha, na chaguo linabaki kwenye session. Kiungo cha kawaida kinafanya hivi, si `navigate`, kwa sababu plug lazima iendeshwe.

## Maandishi yako

Unachopitisha kinaonyeshwa kama kilivyo. Kitafsiri njiani:

```heex
<.button>{gettext("Save")}</.button>
<.data_table id="orders" label={gettext("Orders")} rows={@orders}>
  <:col :let={o} label={gettext("Customer")}>{o.customer}</:col>
</.data_table>
```

Makosa ya fomu yanatoka kwenye domeni ya `errors`, kama katika programu yoyote ya Phoenix.

## Bila Gettext

Programu ya lugha moja inaweza kuishi bila hiyo. `mix moja_ui.init --no-gettext` inaandika `no_gettext.ex` kando ya vijenzi, na vinachukua maandishi yake ya Kiingereza humo. `init` inafanya hivi yenyewe isipopata backend ya Gettext.

Kuhamia Gettext baadaye, weka `"gettext"` ndani ya `moja_ui.json` kuwa backend yako, kama `"MyAppWeb.Gettext"`, na uongeze vijenzi tena kwa `--force`. Hii inaandika juu ya mabadiliko yako, kwa hiyo fanya commit kwanza na uyarudishe kutoka kwenye tofauti.

## Kulia kwenda kushoto

Mwelekeo ni jambo la peke yake: [Kulia kwenda kushoto](/docs/rtl).
