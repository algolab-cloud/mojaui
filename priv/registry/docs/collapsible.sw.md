Sehemu ambayo kichochezi kimoja huonyesha na kuficha.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Ni `<details>` ya kawaida: kichochezi ni `<summary>` yake, kwa hiyo kivinjari chenyewe hufungua na kufunga, na Enter na Space hufanya kazi bila msimbo wetu.

```heex
<.collapsible id="more">
  <.collapsible_trigger class={button_variants(variant: "ghost", size: "sm")}>
    Onyesha zaidi
  </.collapsible_trigger>
  <.collapsible_content>Sehemu iliyobaki ya orodha</.collapsible_content>
</.collapsible>
```

`<summary>` lazima iwe mtoto wa kwanza wa `<details>`, kwa hiyo kichochezi ni `<summary>` unayoipamba (`button_variants/1` hutoa madarasa ya kitufe), si kitufe ndani ya `<summary>`. Kikiwa na aikoni tu, kipe `label`.

## Nani anamiliki hali ya wazi

Bila `on_open_change`, kivinjari ndicho kinachomiliki. `open` ni hali ya kuanzia tu, na LiveView huiacha sifa ya `open` ya kipengele katika masasisho yanayofuata (`phx-mounted={JS.ignore_attributes("open")}`), kwa hiyo sehemu aliyoifungua mtu hubaki wazi seva inaposasisha kilicho ndani yake.

Kwa `on_open_change`, seva ndiyo inayomiliki. Mbofyo kwenye kichochezi hutuma tukio lenye `%{"id" => id, "open" => "true" | "false"}` (hali mpya, kama maandishi), na kidhibiti chako huweka `open`, ambayo uonyeshaji unaofuata huionyesha. Kichochezi kinahitaji tukio hilo hilo, kwa hiyo eneza ramani ya `:let` ya mzizi kwake:

```heex
<.collapsible :let={c} id="more" open={@open} on_open_change="toggle_more">
  <.collapsible_trigger {c}>Onyesha zaidi</.collapsible_trigger>
  <.collapsible_content>…</.collapsible_content>
</.collapsible>
```

Sehemu inayomilikiwa na seva, ikipokea usasishaji katika kipindi kifupi kati ya mbofyo na jibu la kidhibiti chako, inaweza kumulika mara moja.

## Sifa

### collapsible

- `id`: Inahitajika kwa `on_open_change`, ambayo huirudisha kama `id`.
- `open`: Hali ya wazi: hali ya kuanzia, au hali ya seva kwa `on_open_change`.
- `on_open_change`: Jina la tukio au `%JS{}`; seva ndiyo humiliki `open`. Hupokea `%{"id" => id, "open" => "true" | "false"}`, hali ambayo mbofyo unaomba.
- `target`: `phx-target` kwa `on_open_change`.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `<details>`.
- `inner_block`: `collapsible_trigger` na `collapsible_content`. `:let` hutoa `%{for:, open:, on_open_change:, target:}`: ieneze kwenye kichochezi.

### collapsible_trigger

- `label`: Jina kwa teknolojia saidizi (`aria-label`). Linahitajika kichochezi kikiwa na aikoni tu.
- `for`: Kitambulisho cha mzizi, kutoka `:let` ya mzizi.
- `open`: Hali ya wazi ya seva, kutoka `:let` ya mzizi.
- `on_open_change`: Kutoka `:let` ya mzizi.
- `target`: Kutoka `:let` ya mzizi.
- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine, huwekwa kwenye `<summary>`.
- `inner_block`: Maudhui ya kichochezi.

### collapsible_content

- `class`: Madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: Sifa nyingine.
- `inner_block`: Maudhui ya sehemu.

## Kibodi

Mtindo: Disclosure (Show/Hide)

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `Space` | Hufungua au hufunga sehemu inayodhibitiwa na kichochezi chenye kitovu |
| `Tab`, `Shift+Tab` | Huhamisha kitovu hadi kipengele kinachofuata au kilichotangulia kinachoweza kupewa kitovu |
