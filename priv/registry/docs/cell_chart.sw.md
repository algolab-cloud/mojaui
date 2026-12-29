Chati ndogo sana za seli za jedwali: mstari, pau, pete, badiliko, alama na joto.

HTML tu, hakuna JavaScript. Kila moja ni function yake, kwa sababu kila moja inahitaji namba tofauti. Zote zinaandika namba kama maandishi, kwenye skrini au kwa msomaji wa skrini, kwa hiyo umbo au rangi kamwe haisemi peke yake:

```heex
<:col :let={c} label="Visits"><.cell_line points={c.visits} label="Visits, last 7 days" /></:col>
<:col :let={c} label="Spent"><.cell_bar value={c.spent} max={c.budget} target={c.plan} /></:col>
<:col :let={c} label="Done"><.cell_ring value={c.done} max={100} /></:col>
<:col :let={c} label="Change"><.cell_change value={c.change} /></:col>
<:col :let={c} label="Quality"><.cell_score value={c.quality} /></:col>
<:col :let={c} label="Orders"><.cell_heat value={c.orders} max={@most} /></:col>
```

`cell_line` ni mwendo wa thamani: mstari mwembamba na namba ya mwisho kando yake. `cell_bar` ni sehemu ya kitu kizima; kwa `target` alama inasimama mahali thamani inapopaswa kuwa, na maneno yanasema kama imefikiwa. `cell_ring` ni sehemu hiyohiyo kama pete, kwa safu wima nyembamba. `cell_change` ni kupanda au kushuka, kwa mshale na ishara. `cell_score` ni alama kati ya nukta chache. `cell_heat` ni namba juu ya rangi inayokolea kadiri namba inavyokuwa kubwa: toa `max` ileile kwa kila seli ya safu wima.

`display` ni namba unavyoiandika (`"TZS 1.2M"`). Thamani ya `nil` haipo: inaonyesha kistari bila umbo, si sifuri.

## Sifa

- `label`: mstari unaonyesha nini, kwa msomaji wa skrini.
- `points`: namba, na `nil` kwa inayokosekana.
- `value`: namba ya seli. `nil` inaonyesha kistari.
- `max`: kitu kizima, au thamani kubwa zaidi ya safu wima.
- `min`: thamani isiyo na rangi.
- `target`: mahali thamani inapopaswa kuwa: alama kwenye pau.
- `good`: upande au mwelekeo ulio habari njema.
- `display`: namba kama maandishi.
- `show_value`: inaandika namba ya mwisho kando ya mstari.
- `width`: upana wa mstari kwa px.
- `unit`: kinachoandikwa baada ya namba.
- `tone`: rangi, kutoka tokeni za mandhari.
- `class`: madarasa ya ziada. Yanaunganishwa, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengee cha nje.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Hakuna chochote hapa kinachopata fokasi.
