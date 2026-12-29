Ubao wa safu wima ambazo kadi zake mtu anazihamisha ndani ya safu na kwenda nyingine.

```heex
<.kanban id="board" label="Oda" columns={@columns} on_change="move">
  <:card :let={card}>{card.label}</:card>
</.kanban>
```

Inahamisha vitu kwa hati ileile ya `sortable`, kwa hiyo kipanya, kidole na vitufe vyote vinafanya kazi, na badiliko la seva katikati ya uhamisho haliukatishi.

`columns` ni orodha ya ramani: `value` na `label`; `cards`, kila moja na `value` ya pekee na `label`; na ukitaka `limit`, `collapsed`, `tone` na `disabled`. Vingine vyote ndani ya kadi ni vyako, kwa slot ya `:card`.

Ukiachia, `on_change` inatumwa mara moja na `item` (kadi), `from` na `to` (safu), `index` (nafasi mpya, kuanzia 0) na `value` (kadi za safu mpya kwa mpangilio):

```elixir
def handle_event("move", params, socket),
  do: {:noreply, update(socket, :columns, &MojaUI.Components.Kanban.move(&1, params))}
```

Kadi inasubiri jibu mahali papya. Seva isipoihamisha, inateleza kurudi. Eleza sababu kwa taarifa au kando ya ubao.

Safu yenye `limit` inaonyesha "3/4". Ikijaa haichukui kadi kutoka safu nyingine, na inasema hivyo. Kivinjari kinasaidia tu: angalia kikomo kwenye seva pia.

Kwa `on_column_change` kila safu ina kishikio, na tukio ni kama la `sortable`: `Sortable.reorder(columns, params, :value)`. Kwa `on_open_change` kila safu ina kitufe cha kuikunja; unaweka `collapsed`.

## Sifa

- `id`: kitambulisho cha ubao.
- `label`: jina la ubao kwa kisoma skrini.
- `columns`: safu na kadi zake.
- `on_change`: jina la tukio au `%JS{}`; inapokea `item`, `from`, `to`, `index` na `value`.
- `on_column_change`: inaruhusu kuhamisha safu; inapokea `item`, `index` na `value`.
- `on_open_change`: inaruhusu kukunja safu; inapokea `value` na `open`.
- `target`: `phx-target` ya matukio.
- `handle`: kadi nzima ni kishikio (`item`), au kishikio mwanzoni au mwishoni.
- `indicator`: kinachoonyesha mahali papya: `placeholder`, `gap` au `line`.
- `variant`: safu ni trei (`muted`), kisanduku chenye mpaka (`outline`) au bila kitu (`plain`).
- `size`: `sm` ina nafasi ndogo.
- `column_width`: upana wa safu: `sm`, `default`, `lg`, au `fill` inayogawana nafasi.
- `when_full`: kama safu iliyofikia `limit` inachukua kadi (`allow`) au inakataa (`refuse`).
- `disabled`: hakuna kinachohamishika.
- `class`: kwenye kifungashio.
- `column_class`: kwenye kila safu.
- `list_class`: kwenye kadi za safu, kama `max-h-96`.
- `card_class`: kwenye kila kadi.
- `rest`: sifa nyingine zinazopelekwa kwenye kifungashio.
- `card`: kinachoonyeshwa na kadi; `:let` ni kadi.
- `column_action`: mwisho wa kichwa cha safu, kama kitufe; `:let` ni safu.
- `column_footer`: chini ya kadi za safu; `:let` ni safu.
- `empty`: ndani ya safu isiyo na kadi; `:let` ni safu.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab` | Inakwenda kwenye kishikio cha kadi inayofuata, kinachoonekana kikiwa na fokasi |
| `Space`, `Enter` | Inachukua kadi au safu; tena, inaiweka chini |
| `ArrowUp`, `ArrowDown` | Inahamisha kadi ndani ya safu yake |
| `ArrowLeft`, `ArrowRight` | Inahamisha kadi kwenda safu inayofuata yenye nafasi, au safu kwa hatua moja |
| `Home`, `End` | Inaipeleka nafasi ya kwanza au ya mwisho |
| `Escape` | Inairudisha ilipokuwa, hata wakati wa kuburuta |
