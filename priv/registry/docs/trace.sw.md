Orodha ya hatua zenye hali na muda wake, kama vile alichofanya msaidizi.

HTML tu, hakuna JavaScript. Hatua yenye maudhui ni `collapsible`,
`<details>` asilia, kwa hiyo kivinjari huifungua na kuifunga.

```heex
<.trace label="Alichofanya msaidizi">
  <.trace_step id="search" title="Alitafuta madokezo" status="done" duration="sek. 1.2">
    <.trace>
      <.trace_step title="Kusoma plan.md" status="done" duration="sek. 0.3" />
      <.trace_step title="Kusoma old.md" status="error" duration="sek. 0.1" />
    </.trace>
  </.trace_step>
  <.trace_step title="Kuandika jibu" status="running" />
</.trace>
```

Maudhui ya hatua ni chochote: maandishi, msimbo, au `trace` nyingine ya hatua
zilizo ndani yake. Hatua isiyo na maudhui ni mstari tu.

Hatua yenye maudhui inahitaji `id`, ili ibaki wazi au imefungwa jinsi mtu
alivyoiacha, wakati seva inaongeza hatua na kubadilisha hali zake. `open` ni hali
ya kuanzia tu.

`duration` ni maandishi uliyoyapanga mwenyewe, kwa lugha ya msomaji. Hali ina
ikoni, na neno lake kwa kisoma skrini; `icon` huchora nyingine, ya aina ya hatua, na neno
hubaki. Mng'ao mtulivu hupita juu ya kichwa cha hatua inayoendelea, na husimama mtu
akipunguza mwendo. Mabadiliko ya hali hayatangazwi: msomaji
akisubiri matokeo, yaseme katika `role="status"` yako mwenyewe.

## Sifa

- `label`: Jina la orodha kwa visoma skrini. Ipe jina ile ya nje; ya ndani ina jina la hatua yake.
- `class`: Huunganishwa baada ya madarasa ya msingi.
- `rest`: Huwekwa kwenye `<ol>`.
- `inner_block`: Hatua, yaani `trace_step`.

### trace_step

- `id`: Lazima hatua ikiwa na maudhui.
- `title`: Kile ambacho hatua hufanya au ilifanya.
- `status`: Huonyeshwa kama ikoni na kusomwa kama neno: `pending`, `running`, `done`, `error` au `skipped`. `skipped` ni ya hatua iliyorukwa au isiyoruhusiwa.
- `icon`: Ikoni ya aina ya hatua, kama `terminal`, badala ya ile ya hali. Hatua inapoendelea, ikoni inayozunguka hubaki.
- `duration`: Muda uliotumika, kama maandishi: `sek. 1.2`.
- `open`: Kama maudhui huanza yakiwa wazi. Baada ya hapo ni ya kivinjari.
- `class`: Huunganishwa baada ya madarasa ya msingi.
- `rest`: Huwekwa kwenye `<li>`.
- `inner_block`: Kile ambacho hatua huonyesha ikifunguliwa.

## Kibodi

Mtindo: Disclosure (Show/Hide)

| Kitufe | Kitendo |
|---|---|
| `Enter`, `Space` | Hufungua au hufunga hatua yenye kitovu |
| `Tab`, `Shift+Tab` | Husogea hadi hatua inayofuata au iliyotangulia inayofunguka |
