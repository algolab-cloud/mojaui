Mraba mdogo unaoipa ikoni ukubwa na uso uleule kila mahali.

HTML tu, hakuna JavaScript. Kwa mwanzo wa safu ya orodha, juu ya kadi, takwimu au hali tupu:

```heex
<.icon_tile><.icon name="bell" /></.icon_tile>
<.icon_tile variant="soft" tone="success"><.icon name="check" /></.icon_tile>
<.icon_tile variant="solid" size="lg"><.icon name="package" /></.icon_tile>
```

Kigae ndicho kinachoipa ikoni ukubwa, kwa hiyo ikoni haihitaji class yake. `tone` inaipa rangi ya mandhari yako. Kigae cha `solid` kimejazwa rangi, na `warning` na `info` ni rangi za maandishi na nukta tu, kwa hiyo hizo mbili zinatoa `ArgumentError` hapo.

Kigae hakisemi chochote kwa kisoma skrini: weka maana kwenye maandishi yaliyo kando yake.

`hover="grow"` au `hover="tilt"` husogeza kigae au ikoni yake chini ya kielekezi. Kigae kilicho ndani ya kadi, `item`, kiungo au kitufe hufuata hicho, pia kwa kibodi.

## Sifa

- `variant`: uso: `outline`, `raised`, `soft`, `solid` au `frame`.
- `size`: ukubwa: `xs`, `sm`, `default`, `lg` au `xl`.
- `tone`: rangi ya mandhari. `solid` inakubali `primary`, `success` na `destructive`.
- `hover`: `none`, `grow` (kigae kinakua kidogo) au `tilt` (ikoni inageuka kidogo).
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `span`.
- `inner_block`: ikoni moja, au herufi moja au mbili.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
