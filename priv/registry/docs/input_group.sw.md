Sehemu ya kuandika yenye aikoni, maandishi au vitufe ndani ya mpaka wake.

Daraja A: HTML tu, hakuna JavaScript. Kikundi ni kisanduku chenye `role="group"` kinachochora mpaka, pembe na duara la kitovu, kuzunguka `input` au `textarea` tupu na viongezi vingi. Uga ulio ndani ni kijenzi kile kile cha `input` au `textarea` kama kwingineko, kwa hiyo `field`, `type` na uunganisho wa makosa vinafanya kazi kama huko.

```heex
<.input_group>
  <.input_group_addon>
    <.icon name="search" />
  </.input_group_addon>
  <.input_group_input id="search" placeholder="Tafuta" aria-label="Tafuta" />
  <.input_group_addon align="inline-end">
    <.input_group_button size="sm">Nenda</.input_group_button>
  </.input_group_addon>
</.input_group>
```

Sehemu ni za shadcn: `input_group/1`, `input_group_addon/1`, `input_group_button/1`, `input_group_text/1`, `input_group_input/1` na `input_group_textarea/1`. `align` ya kiongezi ni `inline-start` (kawaida), `inline-end`, `block-start` au `block-end`; mbili za block zinaweka kiongezi kwenye mstari wake juu au chini ya textarea.

Kikundi ni umbo lile lile la `input` (`h-9 w-full rounded-md border border-input shadow-xs`), kwa hiyo kinalingana na kimoja kwenye safu. Kinakua pamoja na textarea au kiongezi cha block.

Ndani ya `<.field>`, sambaza ramani ya uga kwenye input iliyo ndani ya kikundi, na acha kikundi kuizunguka:

```heex
<.field :let={c} field={@form[:website]} label="Tovuti">
  <.input_group>
    <.input_group_addon><.input_group_text>https://</.input_group_text></.input_group_addon>
    <.input_group_input {c} />
  </.input_group>
</.field>
```

Kikundi kinachora mpaka wa kosa wakati uga wake una `aria-invalid="true"`.

Kubofya aikoni au kiongezi cha maandishi hakuhamishi kitovu hadi kwenye uga, kwa sababu hilo linahitaji skripti. Weka lebo ya uga mbele yake (`<.label for>`) au mpe kiongezi `<label>` yake ikiwa hilo ni muhimu.

Kitovu: kikundi kinachora duara la uga wa maandishi (duara la ndani la 1.5 px kwa rangi kamili ya `--ring`) uga ulio ndani unapokuwa na kitovu cha kibodi, na uga wenyewe hauchori chochote.

## Sifa

### input_group

- `disabled`: inafifisha viongezi (`data-disabled="true"`). Zima uga wenyewe pia.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kikundi. `role="group"` imewekwa; ongeza `aria-label`.
- `inner_block`: viongezi na uga.

### input_group_addon

- `align`: mahali kiongezi kinapokaa: kabla au baada ya uga, au juu au chini yake (`inline-start`, `inline-end`, `block-start`, `block-end`).
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kiongezi.
- `inner_block`: maudhui ya kiongezi.

### input_group_button

- `type`: aina ya `<button>`: `button` (kawaida), `submit` au `reset`.
- `variant`: mwonekano wa kitufe: `ghost` (kawaida), `default`, `destructive`, `outline`, `secondary` au `link`.
- `size`: `xs` (kawaida), `sm`, `icon-xs` au `icon-sm`.
- `disabled`: inazima kitufe.
- `label`: jina la kitufe kwa teknolojia saidizi. Linahitajika kwa ukubwa wa aikoni, ambao hauna maandishi.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kitufe: `phx-click`, `aria-*`.
- `inner_block`: maudhui ya kitufe.

### input_group_text

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `span`.
- `inner_block`: maandishi.

### input_group_input

- `id`: id ya uga. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: thamani ya sasa. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama kwenye `input`.
- `type`: aina ya sehemu ya kuandika, kama kwenye `input`.
- `disabled`: inazima uga.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `placeholder`, `autocomplete`, `aria-*`, `phx-*`.

### input_group_textarea

- `id`: id ya uga. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: maandishi ya sasa. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama kwenye `textarea`.
- `disabled`: inazima uga.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `textarea`: `rows`, `maxlength`, `placeholder`, `aria-*`, `phx-*`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Vitufe vya kuhariri maandishi vya uga vinatumika, na kitufe kilicho ndani kinafikiwa kwa `Tab`.
