## Matumizi

Kipe kila kipengele `value`, na swap `value` ya kile kinachoonekana. Ni ya seva.

```heex
<.swap value="on">
  <:item value="on"><.icon name="bell" /></:item>
  <:item value="off"><.icon name="x" /></:item>
</.swap>
```

`effect` inasema jinsi inavyobadilika: `fade`, `scale` au `slide`.

```heex
<.swap value="saved" effect="slide" align="start">
  <:item value="editing">Haijahifadhiwa</:item>
  <:item value="saved">Imehifadhiwa</:item>
</.swap>
```

## Jina la kitufe

Kipengele kisichoonekana hakisomwi. Ndani ya kitufe chenye `aria-label`, badilisha jina hilo pamoja na `value`. Pale badiliko lenyewe ni habari, weka swap ndani ya eneo la `role="status"`.

## Swap au button

`button/1` tayari ina hili kwa hali zake yenyewe: weka `state` yake.
