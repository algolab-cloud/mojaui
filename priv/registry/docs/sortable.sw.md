Safu, vigae au vitu vilivyopangwa ndani ya vingine ambavyo mtu anavipanga upya.

```heex
<.sortable id="steps" label="Hatua" on_change="reorder">
  <:item :for={step <- @steps} value={step.id} label={step.name}>{step.name}</:item>
</.sortable>
```

Seva inamiliki mpangilio. Ukiachia, `on_change` inatumwa mara moja, na orodha inabaki kama ulivyoiacha mpaka seva ijibu. Jibu likiwa na mpangilio mwingine, au ule wa zamani, vitu vinateleza kwenda huko. Kwa hiyo unakataa badiliko kwa kutofanya chochote.

```elixir
def handle_event("reorder", params, socket),
  do: {:noreply, update(socket, :steps, &MojaUI.Components.Sortable.reorder(&1, params))}
```

`params` ina `id`, `value` (thamani zote kwa mpangilio mpya), `item` (kilichohamishwa) na `index` (nafasi yake mpya, kuanzia 0). Zinatoka kwenye kivinjari: `reorder/3` inapanga vitu vyako mwenyewe tu, lakini hakikisha mtu huyo anaruhusiwa.

`layout="list"` ni kimoja chini ya kingine, `row` ni kando kwa kando na `grid` ni vigae vinavyoshuka mstari. Weka idadi ya safu wima za `grid` kwa `list_class`, kama `list_class="grid-cols-3"`.

`handle="start"` na `end` zinachora kishikio kwenye kila kitu. Kwa `handle="item"` kitu kizima ndicho kishikio; kwenye skrini ya kugusa baada ya kubonyeza kwa muda mfupi, ili ukurasa uendelee kusogea. Kwa `handle="custom"` weka `sortable_handle` unapotaka.

`indicator="placeholder"` inahamisha nakala iliyofifia, `gap` inaonyesha kisanduku kitupu, na `line` haihamishi kitu mpaka uachie, inachora mstari tu.

Kwa vitu ndani ya vingine, toa orodha moja bapa, kila kimoja na `depth` yake (0 ni juu kabisa), na weka `max_depth`. Kitu kinaenda na vilivyo chini yake. Tukio lina pia `depth` na `parent`, na `reorder/3` inaandika kina kipya.

Badiliko la seva katikati ya uhamisho haliukatishi. Kitu chenyewe kikiondolewa, uhamisho unaisha. Vitu vya stream ya LiveView haviwezi kutolewa hapa.

## Sifa

- `id`: vitambulisho vya vitu vinatokana nacho.
- `label`: jina la orodha kwa kisoma skrini. Linahitajika bila `aria-labelledby`.
- `on_change`: jina la tukio au `%JS{}`; inapokea `id`, `value`, `item` na `index`.
- `target`: `phx-target` ya `on_change`.
- `layout`: `list`, `row` au `grid`.
- `handle`: kishikio mwanzoni (`start`), mwishoni (`end`), kitu kizima (`item`) au chako (`custom`).
- `indicator`: kinachoonyesha mahali papya: `placeholder`, `gap` au `line`.
- `variant`: kila kitu ni kadi (`cards`), kisanduku kimoja chenye mistari (`lines`) au bila mwonekano (`plain`).
- `size`: `sm` ina nafasi ndogo.
- `max_depth`: kina cha juu cha vitu ndani ya vingine. 0 ni orodha bapa.
- `indent`: ngazi moja inaingia ndani kiasi gani, kwa pikseli.
- `disabled`: hakuna kinachohamishika; vishikio vinafichwa.
- `class`: kwenye kifungashio.
- `list_class`: kwenye orodha, kama `grid-cols-4` au `gap-1`.
- `item_class`: kwenye kila kitu.
- `rest`: sifa nyingine zinazopelekwa kwenye kifungashio.
- `item`: kitu kimoja, chenye `value`, `label`, na ukitaka `depth`, `disabled` na `class`.
- `empty`: kinachoonekana kukiwa hakuna vitu.

### sortable_handle

- `for`: `id` ya `sortable`.
- `label`: jina la kitu.
- `disabled`: kishikio hakifanyi kazi.
- `on_focus`: kinaonekana kikiwa na fokasi tu, kwenye kona ya kitu.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `button`.
- `inner_block`: aikoni nyingine badala ya kishikio.

### move_area

- `id`: kitambulisho cha kifungashio.
- `indicator`: kama kwenye `sortable`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: orodha zenye sifa za `list_attrs/2` na vitu vyenye `item_attrs/3`.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Space`, `Enter` | Kwenye kishikio, inachukua kitu; tena, inakiweka chini |
| `ArrowUp`, `ArrowDown` | Inahamisha kitu juu au chini; kwenye vigae, kwa mstari |
| `ArrowLeft`, `ArrowRight` | Inakihamisha kando; kwa vitu ndani ya vingine, inabadilisha kina |
| `Home`, `End` | Inakipeleka nafasi ya kwanza au ya mwisho |
| `Escape` | Inakirudisha kilipokuwa, hata wakati wa kuburuta |
| `Tab` | Inakirudisha na kuendelea mbele |
