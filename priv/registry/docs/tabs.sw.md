Paneli za maudhui mahali pamoja, zinazoonyeshwa moja baada ya nyingine kwa safu ya vichupo.

Daraja C: vichupo vya UI SDK (`import "moja_ui/tabs"`). Mkakati: attrs. Paneli zinabaki hai, kwa hiyo fomu, safu zinazoingia na masasisho ya seva ndani yake zinaendelea kufanya kazi (`docs/decisions/M0-01-container-strategy.md`).

```heex
<.tabs id="account-tabs" value={@tab} on_change="tab">
  <.tabs_list for="account-tabs" label="Mipangilio ya akaunti">
    <.tabs_trigger for="account-tabs" value="account">Akaunti</.tabs_trigger>
    <.tabs_trigger for="account-tabs" value="password">Nenosiri</.tabs_trigger>
  </.tabs_list>
  <.tabs_content for="account-tabs" value="account">…</.tabs_content>
  <.tabs_content for="account-tabs" value="password">…</.tabs_content>
</.tabs>
```

Kila sehemu inapokea `for`, yaani `id` ya `tabs` yake. Vijenzi vya kazi havishirikiani muktadha, na UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu, kwa hiyo kila sehemu inatengeneza `id` yake kutoka kwake: `account-tabs-list`, `account-tabs-trigger-account`, `account-tabs-trigger-account-button`, `account-tabs-content-account`. Kichupo na paneli yake hushiriki `value` moja, ambayo pia inaingia kwenye `id` hizo, kwa hiyo tumia herufi, tarakimu, `-` na `_` tu (kingine chochote kinakuwa `-`).

## Kichupo kilichochaguliwa

- Seva ndiyo inayomiliki `value`. Ikibadilisha, kichupo hicho huchaguliwa bila tukio lolote kurudi kwa seva (`pushCount` haibadiliki).
- Mtumiaji akichagua kichupo (kwa kubofya, au kwa kitufe cha mshale uchaguzi ukiwa wa moja kwa moja), `on_change` inapokea `%{"id" => "account-tabs", "value" => "password"}`, ili hali ya seva ifuate. Bila `on_change` seva haiambiwi, na uchaguzi unabaki kwenye kivinjari.
- `activation="manual"` husogeza kitovu kwa vitufe vya mishale na huchagua kwa `Enter` au `Space`, kwa paneli zinazochelewa kuonekana.
- Kabla LiveView haijaunganishwa, vipengele vya UI SDK bado havijafafanuliwa: vichupo havionyeshi uchaguzi na kila paneli imefichwa, isipokuwa yenye `selected`: iweke kwenye paneli ya `value`, ili isichelewe kuonekana.

## Viungo vyenye umbo la vichupo

Safu ya viungo vinavyobadilisha URL (`patch` au `navigate`) ni urambazaji, si orodha ya vichupo: kila kiungo hufungua ukurasa wake. Tumia `nav_tabs/1` kwa hilo. Inatoa `<nav>` yenye viungo vya kawaida kwa umbo lilelile, huweka alama `aria-current="page"` kwenye kiungo cha sasa, na hufikiwa kwa `Tab` kama kiungo kingine chochote.

## Sifa

### tabs

- `id`: `id` ya vichupo. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `value`: `value` ya kichupo kilichochaguliwa (neno au atomu). Seva ndiyo inayoimiliki; ikibadilisha, kichupo hicho huchaguliwa na hakuna tukio linalorudi. `nil` huchagua kichupo cha kwanza kinachoruhusiwa.
- `on_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akichagua kichupo: `%{"id" => id, "value" => value}`.
- `target`: `phx-target` ya `on_change`.
- `orientation`: vitufe vipi vya mishale vinasogeza kati ya vichupo, na mpangilio: safu juu ya paneli, au safu wima kando yake.
- `activation`: `automatic` huchagua kichupo mara vitufe vya mishale vinapokifikia. `manual` husubiri `Enter` au `Space`.
- `class`: madarasa ya ziada kwenye kipengele cha vichupo, kinachopanga orodha na paneli.
- `rest`: sifa nyingine kwenye kifuniko, ambacho ni `display: contents`.
- `inner_block`: `tabs_list` moja na paneli za `tabs_content`.

### tabs_list

- `for`: `id` ya `tabs` ambayo sehemu hii ni yake.
- `label`: jina la orodha ya vichupo kwa teknolojia saidizi (`aria-label`). Liweke ukurasa usipokuwa na kichwa kinachotaja vichupo.
- `variant`: `default`: kichupo kilichochaguliwa kinakaa juu ya njia yenye rangi hafifu. `line`: mstari chini yake ndio alama.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: sehemu za `tabs_trigger`.

### tabs_trigger

- `for`: `id` ya `tabs` ambayo sehemu hii ni yake.
- `value`: huunganisha kichupo na `tabs_content` yenye thamani ileile (neno au atomu).
- `disabled`: kichupo hakiwezi kuchaguliwa. Kinabaki kufikiwa kwa vitufe vya mishale, kama APG inavyotaka.
- `class`: madarasa ya ziada kwenye kitufe cha kichupo.
- `rest`: sifa nyingine kwenye kitufe cha kichupo.
- `inner_block`: maandishi ya kichupo, na aikoni ukipenda.

### tabs_content

- `for`: `id` ya `tabs` ambayo sehemu hii ni yake.
- `value`: `value` ya `tabs_trigger` ambayo paneli hii ni yake.
- `selected`: huonyesha paneli kabla hati (script) haijafika. Iweke kwenye paneli ya `value` ya vichupo; ukurasa ukishaunganishwa, `value` pekee ndiyo inayoamua.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maudhui ya paneli.

### nav_tabs

- `id`: `id` ya `<nav>`, si lazima.
- `label`: jina la urambazaji kwa teknolojia saidizi (`aria-label` kwenye `<nav>`).
- `value`: `value` ya kiungo cha sasa, kinachopata `aria-current="page"`.
- `variant`: kama kwenye `tabs_list`.
- `class`: madarasa ya ziada kwenye safu ya viungo.
- `rest`: sifa nyingine kwenye `<nav>`.
- `item`: kiungo kimoja, chenye `value` na `navigate`, `patch` au `href`.

## Kibodi

Mtindo: Tabs

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huingiza kitovu kwenye orodha ya vichupo, kwenye kichupo kilichochaguliwa; kutoka hapo, kwenye paneli iliyochaguliwa |
| `ArrowRight`, `ArrowLeft` | Huhamishia kitovu kwenye kichupo kinachofuata au kilichotangulia na kukichagua (vichupo vya mlalo). Kitovu huzunguka pande zote mbili |
| `ArrowDown`, `ArrowUp` | Huhamishia kitovu kwenye kichupo kinachofuata au kilichotangulia na kukichagua (vichupo vya wima) |
| `Home`, `End` | Huhamishia kitovu kwenye kichupo cha kwanza au cha mwisho na kukichagua |
| `Enter`, `Space` | Huchagua kichupo chenye kitovu (kwa `activation="manual"`) |

`nav_tabs` ni viungo vya kawaida: `Tab` husogeza kati yake, na `Enter` hufuata kiungo.
