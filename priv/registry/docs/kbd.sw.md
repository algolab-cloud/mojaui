Kitufe cha kibodi, kama kinavyoandikwa kwenye kidokezo au menyu.

Maandishi ya HTML tu, hakuna JavaScript. `kbd/1` ni kitufe kimoja, `kbd_group/1` ni mchanganyiko wa vitufe. Madarasa ni ya shadcn/ui new-york v4, pamoja na rangi inazochukua ndani ya tooltip (`[data-slot=tooltip-content]`).

```heex
Bonyeza <.kbd_group><.kbd>Ctrl</.kbd><.kbd>K</.kbd></.kbd_group> kutafuta.

<.kbd label="Command"><.icon name="command" class="size-3" /></.kbd>
```

Kitufe chenye aikoni tu hakina maandishi kwa kisoma-skrini, kwa hiyo kipe `label`: inasomwa badala ya aikoni, na haionekani kwa macho. `icon/1` inachora `size-4` isipoambiwa vinginevyo, kwa hiyo weka `class="size-3"` kupata aikoni ya 12 px ya vitufe vya shadcn.

`kbd_group` yenyewe ni `<kbd>`, kwa hiyo mchanganyiko unasomeka kama pembejeo moja, kama HTML inavyoeleza.

`size` ni `sm`, `default` au `lg`. `variant` ni uso: `outline` una mstari, na `raised` unaonekana kama kitufe unachoweza kubonyeza. `pressed` huonyesha kitufe kikiwa kimeshikiliwa, kwa kidokezo kinachojibu mtu anachoandika: seva ndiyo inayoiweka, na kitufe cha `raised` huzama.

```heex
<.kbd variant="raised" pressed={@key == "k"}>K</.kbd>
```

`pressed` ni mwonekano tu. Haimwambii kisoma-skrini chochote.

## Sifa

- `variant`: uso: `default` (tulivu), `outline` (mstari) au `raised` (kitufe kilichoinuka).
- `size`: kimo: `sm` (18 px), `default` (20 px) au `lg` (28 px).
- `pressed`: huonyesha kitufe kikiwa kimeshikiliwa. Ni mwonekano tu.
- `label`: maandishi kwa kisoma-skrini, badala ya aikoni. Hayaonekani kwa macho. Yaweke kitufe kikionyesha aikoni tu.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `kbd`.
- `inner_block`: kitufe: jina lake, alama au aikoni.

### kbd_group

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitufe viwili au zaidi vya `kbd`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
