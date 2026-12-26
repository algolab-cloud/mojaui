Chati ya safu zilizopangwa juu ya nyingine kwa wakati, inayochorwa kwenye seva kwa HTML.

HTML tu, hakuna JavaScript. Kila kipengele cha `data` ni `%{label: "09", values: [3, 2, 1]}`, thamani moja kwa kila mfululizo wa `series`. Mfululizo ni `%{name: "Wafanyakazi", color: "chart-1"}`; `color` ni `"chart-1"` hadi `"chart-5"`, `"primary"`, `"success"` au `"destructive"`, na `hatch: true` huuchora kwa mistari ya mshazari ili utofautiane bila rangi.

```heex
<.time_chart
  id="calls-by-hour"
  title="Simu za leo kwa saa"
  x_label="Saa"
  every={2}
  series={[%{name: "Wafanyakazi", color: "chart-1"}, %{name: "AI", color: "chart-3"}]}
  data={[%{label: "08", values: [2, 1]}, %{label: "09", values: [3, 2]}]}
  cap={%{value: 16, label: "njia 16"}}
/>
```

Wazi kwa kawaida; `framed` huchora mpaka. Safu ni nyembamba, kipande cha juu tu ndicho chenye pembe za mviringo (4 px), na vipande hutenganishwa kwa pengo la 2 px. Mhimili wa y huzungusha safu kubwa zaidi juu hadi hatua nne sawa. `cap` huchora mstari wa kikomo wenye vitone. Safu inaonyesha nambari zake kwa kidokezo cha kivinjari ikielekezewa kielekezi.

`x_label` inahitajika (ni jina la safu wima ya kwanza ya jedwali) na kuchora bila hiyo kunatoa `ArgumentError`. Mchoro ni `aria-hidden`: jedwali lililofichwa lina nambari zile zile kwa visoma-skrini, na `title` kama kichwa chake. Maandishi yanayoonekana yanatoka kwa mtumiaji wa kijenzi, kwa hiyo yeye ndiye anayetafsiri.

## Sifa

- `time_chart`: `title` (lazima), `title_tag` (ngazi ya kichwa: `h2`, `h3` au `h4`; `h3` kawaida), `series` (lazima), `data` (lazima), `x_label` (lazima), `max`, `cap`, `every`, `height` (170 kawaida), `note`, `framed`, `id`, `class`, `rest`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Hakuna chochote hapa kinachopata kitovu.
