Kitufe, au kiungo kinachofanana na kitufe.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Linatoa `<button>`, au kiungo ukiweka `navigate`, `patch` au `href`, na madarasa yale yale. Aina na ukubwa ni vya shadcn/ui new-york v4.

```heex
<.button>Hifadhi</.button>
<.button variant="outline" size="sm" phx-click="refresh">Onyesha upya</.button>
<.button variant="destructive" loading={@deleting}>Futa</.button>
<.button navigate="/payments">Angalia malipo</.button>
<.button size="icon" label="Funga"><.icon name="x" /></.button>
```

Kiungo kilichozimwa hakina `href` na kina `aria-disabled="true"`, kwa sababu kiungo hakina hali ya `disabled`. Ukiweka `loading`, kitufe kinazimwa, kinapata `aria-busy="true"`, na mbele ya maudhui kunaonekana kiashiria cha kuzunguka na neno "Inapakia" (kwa wasomaji wa skrini tu).

Ukubwa wa aikoni (`icon`, `icon-xs`, `icon-sm`, `icon-lg`) hauna maandishi yanayoonekana, kwa hiyo `label` inahitajika: inakuwa `aria-label`. Ukiisahau, kuonyesha kitufe kunatoa `ArgumentError`.

`button_variants/1` inarudisha madarasa yale yale kama maandishi, ili kijenzi kingine (kiungo cha kurasa, kitendo cha dirisha) kiyatumie.

## Sifa

- `type`: aina ya `<button>`: `button` (kawaida), `submit` au `reset`. Haitumiki kitufe kikiwa kiungo.
- `variant`: mwonekano: `default`, `destructive`, `outline`, `secondary`, `ghost` au `link`.
- `size`: ukubwa: `default`, `xs`, `sm`, `lg`, `icon`, `icon-xs`, `icon-sm` au `icon-lg`. Ukubwa wa `icon` ni miraba na unahitaji `label`.
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `loading`: inazima kitufe, inaweka `aria-busy`, na inaonyesha kiashiria cha kuzunguka na neno la "Inapakia" lililofichwa mbele ya maudhui.
- `disabled`: inazima kitufe. Kiungo kinakosa `href` na kinapata `aria-disabled="true"`.
- `label`: jina la kitufe kwa teknolojia saidizi (`aria-label`). Inahitajika kwa ukubwa wa aikoni.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `button` au kiungo: `phx-click`, `form`, `name`, `value`, `aria-*`.
- `inner_block`: maudhui ya kitufe.

## Kibodi

Mtindo: Button

| Key | Action |
| --- | --- |
| `Enter` | Huwasha kitufe, au hufuata kiungo |
| `Space` | Huwasha kitufe (kiungo hakiwashwi na Space) |
