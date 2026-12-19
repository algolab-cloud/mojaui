Kitufe chenye hali mbili: kimewashwa au kimezimwa.

Daraja A: maandishi ya HTML tu, hakuna JavaScript yetu. Ni `<button>` yenye `aria-pressed`, ambayo msomaji wa skrini hutangaza kama "kimebonyezwa". Aina na ukubwa ni vya shadcn/ui new-york v4.

```heex
<.toggle label="Nzito" value="bold" on_change="format" target={@myself} pressed={@bold}>
  <.icon name="bold" />
</.toggle>
```

Njia mbili za kumiliki hali:

- Kwa `on_change`, seva ndiyo humiliki. Mbofyo hutuma tukio lenye `%{"value" => value, "pressed" => "true" | "false"}` (hali ambayo mbofyo unaomba, kama maandishi), na kidhibiti chako huweka `pressed`, ambayo uonyeshaji unaofuata huionyesha. Seva inaweza pia kuweka `pressed` yenyewe.
- Bila hiyo, kivinjari ndicho humiliki. `pressed` ni hali ya kuanzia tu: mbofyo hubadilisha `aria-pressed` kwa amri ya JS ya LiveView (`JS.toggle_attribute`), na LiveView huiacha sifa hiyo katika masasisho yanayofuata (`phx-mounted={JS.ignore_attributes("aria-pressed")}`).

Kitufe cha kubadilisha kisicho na maandishi yanayoonekana hakina jina, kwa hiyo kinatoa `ArgumentError` wakati wa kuonyesha isipokuwa kikiwa na `label` (`aria-label` yake).

`toggle_variants/1` hurudisha madarasa yale yale kama maandishi, ili kijenzi kingine kiyatumie.

## Sifa

- `pressed`: kama kitufe kimewashwa. Hali ya kuanzia, au hali ya seva kwa `on_change`.
- `value`: `value` ya kitufe. LiveView huituma kama `value` pamoja na tukio, ili kidhibiti kimoja kihudumie vitufe vingi.
- `on_change`: jina la tukio au `%JS{}`; seva ndiyo humiliki `pressed`. Hupokea `%{"value" => value, "pressed" => "true" | "false"}`, hali ambayo mbofyo unaomba.
- `target`: `phx-target` kwa `on_change`.
- `variant`: mwonekano: `default` au `outline`.
- `size`: ukubwa: `default`, `sm` au `lg`.
- `disabled`: huzima kitufe.
- `label`: jina kwa teknolojia saidizi (`aria-label`). Linahitajika kitufe kisipokuwa na maandishi yanayoonekana.
- `id`: inahitajika bila `on_change` (kivinjari ndicho kinachomiliki hali).
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye `<button>`: `form`, `name`, `aria-*`.
- `inner_block`: maudhui ya kitufe.

## Kibodi

Mtindo: Button

| Kitufe | Kitendo |
| --- | --- |
| `Enter`, `Space` | Hubadilisha kitufe kati ya kimebonyezwa na hakijabonyezwa |
