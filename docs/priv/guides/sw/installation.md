# Usakinishaji

Kutoka folda tupu hadi skrini ya kwanza, na vivyo hivyo kwa programu uliyonayo tayari.

## Unachohitaji

- Elixir 1.18 au mpya zaidi.
- Phoenix LiveView 1.1 au mpya zaidi. Programu ya `mix phx.new` 1.8 inayo.
- Tailwind CSS 4, pamoja na kifurushi cha `tailwind` ambacho Phoenix inakiweka.
- Node haihitajiki. esbuild ya Phoenix inatosha. Maktaba ya chati ya hiari pekee ndiyo inatoka npm.

## Programu mpya

### 1. Tengeneza programu

```sh
mix phx.new my_app
cd my_app
```

### 2. Ongeza kifurushi

mojaui bado haiko kwenye Hex. Hadi iwepo, ichukue kutoka [GitHub](https://github.com/algolab-cloud/mojaui):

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

`mix.lock` inahifadhi toleo hasa ulilopata; `mix deps.update moja_ui` inaleta jipya zaidi.

Ili kufanyia kazi mojaui yenyewe, tumia `{:moja_ui, path: "../moja_ui"}` na uiunganishe mara moja kwa `ln -s ../../moja_ui deps/moja_ui`. esbuild inatafuta vifurushi ndani ya `deps/`, na kitegemezi cha njia (path) hakimo humo. Bila kiungo, ujenzi unasimama na `Could not resolve "moja_ui/dialog"`.

### 3. Iandae

```sh
mix moja_ui.init
```

Inaorodhesha faili itakazoandika na kuuliza kabla ya kufanya hivyo. Kuangalia tu, endesha `mix moja_ui.init --dry-run`.

### 4. Mistari miwili kwa mkono

`init` haihariri kamwe moduli yako ya web. Inachapisha cha kuweka ndani ya `html_helpers` katika `lib/my_app_web.ex`:

```elixir
import MyAppWeb.CoreComponents, except: [button: 1, icon: 1, input: 1, table: 1]
use MyAppWeb.Components.UI
```

`CoreComponents` ya Phoenix ina `button`, `icon`, `input` na `table` zake. `except:` inaiachia mojaui majina hayo, na sehemu nyingine ya `CoreComponents` inafanya kazi kama zamani.

### 5. Ongeza vijenzi

```sh
mix moja_ui.add button card field input
```

Kijenzi kinaleta vile kinavyovihitaji, kwa hiyo `label` inakuja na `field`. Vinawekwa ndani ya `lib/my_app_web/components/ui/` na vinapatikana kila mahali unapotumia `use MyAppWeb, :live_view` au `:html`.

### 6. Vitumie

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
          <.card_description>Your first mojaui screen.</.card_description>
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

Ipe njia katika `lib/my_app_web/router.ex`, kando ya ukurasa uliopo:

```elixir
live "/hello", HelloLive
```

Endesha `mix phx.server` na ufungue `/hello`.

## Programu uliyonayo tayari

Hatua ni zilezile kuanzia hatua ya 2. Kagua haya kwanza:

- **Tailwind 4.** Mandhari inatumia `@theme inline` na `@custom-variant`, ambazo Tailwind 3 haizijui.
- **Hook ndani ya faili za vijenzi.** `mix.exs` inahitaji `compilers: [:phoenix_live_view] ++ Mix.compilers()`, na `app.js` inahitaji hook kutoka `phoenix-colocated/my_app`. Programu mpya za Phoenix 1.8 zina vyote viwili.
- **Socket kwenye window.** Acha `window.liveSocket = liveSocket` ndani ya `app.js`. Wijeti zinatuma matukio yake kupitia hiyo.
- **Majina yanayogongana.** Kama una vijenzi vinavyoitwa `card` au `dialog`, viondoe kama katika hatua ya 4, au chagua jina lingine la moduli kwa `--namespace`. Jina la moduli linatenganisha faili, si majina ya function.

Si lazima ubadilishe kila kitu kwa mara moja. Vijenzi vya zamani na vipya vinaweza kukaa kwenye ukurasa mmoja.

## Umbrella

Weka kitegemezi kwenye programu ya web, `apps/my_app_web/mix.exs`, na uendeshe amri kutoka folda hiyo:

```sh
cd apps/my_app_web
mix moja_ui.init
mix moja_ui.add button dialog
```

Vijenzi vinakwenda `apps/my_app_web/lib/my_app_web/components/ui/`. Kwa kitegemezi cha njia, kiungo kinakaa ndani ya `deps/` ya umbrella yenyewe, na `init` inachapisha amri yake.

## Programu isiyo na Gettext

`init` inaona kuwa hakuna backend ya Gettext na inaandika moduli ndogo inayorudisha maandishi ya Kiingereza. Ukiwa na backend unaweza kuomba hivyo hivyo kwa `mix moja_ui.init --no-gettext`. Angalia [Lugha](/docs/languages).

## Kinachobadilishwa na init

| Faili | Badiliko |
|---|---|
| `assets/css/moja_ui.css` | Mpya. Mandhari: rangi, pembe na hali ya giza. |
| `assets/css/app.css` | `@import` moja baada ya ile ya Tailwind. Variant ya giza ya Phoenix inakuwa maoni, kwa sababu ya mojaui inachukua nafasi yake na inajua `data-theme="dark"` pia. |
| `assets/js/moja_ui.js` | Mpya. Import moja kwa kila wijeti unayosakinisha. |
| `assets/js/app.js` | Mstari mmoja: `import "./moja_ui"`. |
| `lib/my_app/application.ex` | `TwMerge.Cache` ikiwa mtoto wa kwanza. Inahifadhi madarasa yaliyounganishwa kwenye kumbukumbu. |
| `lib/my_app_web/components/ui/ui.ex` | Mpya. Inaleta kila kijenzi kilichosakinishwa. |
| `lib/my_app_web/components/ui/icon.ex` | Mpya. Aikoni, ambazo vijenzi vingi vinazihitaji. |
| `moja_ui.json` | Mpya. Kilichosakinishwa. Iweke kwenye Git. |

Kuendesha `init` tena hakubadilishi chochote. Kama faili yako moja haina mahali salama pa kuweka mstari, `init` inaiacha faili hiyo na kuchapisha mstari.

## Kuhusu daisyUI

`mix phx.new` inaongeza daisyUI. Inaweza kubaki: zote mbili zinafanya kazi kwenye ukurasa mmoja. Kuiondoa, futa sehemu tatu za `@plugin` za daisyUI ndani ya `app.css` na mstari wake ndani ya `mix.exs`, kisha badilisha madarasa yake ndani ya `layouts.ex` na `core_components.ex`.

## Ikague

```sh
mix moja_ui.doctor
```

Inasema `0 errors, 0 warnings` nakala, imports, mandhari na tafsiri zinapolingana.

Kinachofuata: [Amri](/docs/cli), au badilisha rangi katika [Mandhari](/docs/theming).
