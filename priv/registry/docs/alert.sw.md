Ujumbe mfupi unaojitokeza kwenye ukurasa: kidokezo, matokeo, tatizo.

HTML tu, hakuna JavaScript. Sehemu tatu, kama shadcn/ui new-york v4: `alert/1`, `alert_title/1` na `alert_description/1`, pamoja na aikoni ya hiari.

```heex
<.alert>
  <:icon><.icon name="info" /></:icon>
  <.alert_title>Tahadhari</.alert_title>
  <.alert_description>Unaweza kuongeza vijenzi kwenye programu yako.</.alert_description>
</.alert>

<.alert variant="destructive">
  <:icon><.icon name="circle-alert" /></:icon>
  <.alert_title>Malipo hayakufanikiwa</.alert_title>
  <.alert_description>Angalia taarifa za kadi kisha ujaribu tena.</.alert_description>
</.alert>
```

`success`, `warning` na `info` ni rangi hafifu yenye ikoni ya rangi; maandishi hubaki na rangi ya ukurasa.

Slot ya `icon` ni ya hiari. Ikiwepo, aikoni ina safu yake (`size-4`, rangi ileile ya maandishi); isipokuwepo, maandishi yanatumia upana wote.

Jukumu linaonyesha ujumbe una sauti gani. Kila alert isipokuwa `destructive` ni `role="status"`: eneo la tangazo la upole, linasomwa linapotokea bila kukatiza. Alert ya `destructive` ni `role="alert"`: linasomwa mara moja. Weka `role` kuchagua jingine. Alert iliyopo ukurasa unapopakiwa haitangazwi kwa vyovyote; eneo la tangazo hutangaza kinachoongezwa, kwa hiyo onyesha matokeo kwa `:if={@saved}`.

Kijenzi hiki kimoja pia ni taarifa fupi ya ndani chini ya kichwa cha ukurasa (imehifadhiwa, imeshindikana, tahadhari): kichwa peke yake au maelezo peke yake yanatosha.

## Sifa

### alert

- `variant`: mwonekano: `default`, `destructive`, `success`, `warning` au `info`.
- `role`: `alert` kwa `destructive`, `status` kwa nyingine, isipokuwa uweke jingine.
- `dismissible`: kitufe cha kufunga. Kinahitaji `id`.
- `on_dismiss`, `target`: tukio linalotumwa linapofungwa.
- `animate`: linafifia na kupanda mahali pake linapoonekana mara ya kwanza.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele cha nje.
- `icon`: aikoni ya hiari, kwa kawaida `<.icon name="info" />`. Ni pambo tu.
- `inner_block`: kichwa na maelezo.

### alert_title

- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine.
- `inner_block`: maandishi ya kichwa.

### alert_description

- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine.
- `inner_block`: maandishi ya maelezo.

## Kibodi

Mtindo: Alert

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi na haina kitendo.
