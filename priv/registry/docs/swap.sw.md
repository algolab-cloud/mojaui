Moja kati ya maudhui kadhaa mahali pamoja, yenye mwendo mdogo inapobadilika.

```heex
<.swap value={if @muted, do: "off", else: "on"}>
  <:item value="on"><.icon name="bell" /></:item>
  <:item value="off"><.icon name="x" /></:item>
</.swap>
```

HTML na CSS tu, hakuna JavaScript. Kila kipengele kiko kwenye ukurasa tangu mwanzo, mahali pamoja, kwa hiyo nafasi ina ukubwa wa kikubwa zaidi na hakuna kinachosogea kando yake. Visivyoonekana havisomwi na kisoma skrini na havipati kitovu.

`value` ni ya seva. `effect` inasema jinsi inavyobadilika: `fade`, `scale` (kwa aikoni) au `slide`.

Ndani ya kitufe chenye jina lake (`aria-label`), badilisha na jina hilo pia. Pale badiliko lenyewe ni habari, iweke ndani ya eneo la `role="status"`.

## Sifa

- `value`: `value` ya kipengele kinachoonekana.
- `effect`: `fade`, `scale` au `slide`.
- `align`: mahali pa kipengele chembamba: `start`, `center` au `end`.
- `item`: maudhui moja, yenye `value` na `class`.
- `id`, `class`, `rest`: kama kawaida, kwenye `span` ya nje.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
