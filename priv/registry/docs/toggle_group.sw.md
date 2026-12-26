Safu ya vitufe vya kuwasha na kuzima vinavyoshiriki thamani moja, kama muundo wa maandishi au kubadili mwonekano.

Kimejengwa juu ya kikundi cha vitufe vya kuwasha cha UI SDK (`import "moja_ui/toggle_group"`).

```heex
<.toggle_group id="format" type="multiple" value={@format} on_change="format"
               label="Muundo wa maandishi" variant="outline">
  <:item value="bold">Herufi nzito</:item>
  <:item value="italic">Herufi za mlalo</:item>
  <:item value="up" icon="arrow-up" label="Panga kwa kupanda" />
</.toggle_group>
```

Kila `:item` ni kitufe chenye `aria-pressed`. Kwa `type="single"` kubonyeza kimoja huachilia vingine, na kubonyeza kilichobonyezwa tena hukiachilia; kwa `type="multiple"` kila kimoja hubaki kimebonyezwa hadi kibonyezwe tena. Kikundi ni kituo kimoja cha `Tab`, na vitufe vya mishale husogeza kati ya vitufe vyake bila kuvibonyeza.

Kitufe kinaweza kuwa na aikoni ya Lucide (`icon`), inayoonyeshwa kabla ya maandishi yake. Kitufe chenye aikoni bila maandishi kinahitaji `label`, jina lake kwa teknolojia saidizi: kukitoa bila jina hilo hurusha `ArgumentError`. Weka `label` ileile hali yoyote: kisoma skrini tayari kinasema kama kitufe kimebonyezwa.

## Thamani

- `type="single"`: `value` ni thamani ya kitufe kilichobonyezwa au `nil`, na `on_change` inapokea `%{"id" => id, "value" => "bold"}` (au `nil`).
- `type="multiple"`: `value` ni orodha, na `on_change` inapokea `%{"id" => id, "value" => ["bold", "italic"]}`, kwa mpangilio wa vitufe.
- Seva ndiyo inayomiliki `value`. Ikibadilisha, vitufe vingine hubonyezwa bila tukio lolote kurudi. Bila `on_change` seva haiambiwi.
- Seva ikikataa chaguo, vitufe vinarudi kwenye thamani yake. Ongeza `data-moja-controlled` kama inaweza kukataa hata chaguo la kwanza kabisa.
- Thamani hulinganishwa kama maneno; atomu zinakubaliwa.

Kifuniko kina `phx-update="ignore"`, kwa hiyo sasisho halifuti kamwe kile UI SDK iliandika. Vitufe vikibadilika (thamani, majina, aikoni au maandishi mengine), `id` ya kifuniko hubeba hashi fupi yake, ili LiveView ikiweke upya kikundi. Kubadilika kwa `value` peke yake hakukiweki upya.

## Sifa

### toggle_group

- `id`: `id` ya kikundi, inayotumwa katika kila `on_change`. Kifuniko huongeza hashi vitufe vikibadilika.
- `type`: `single`: kitufe kimoja tu kwa wakati. `multiple`: idadi yoyote.
- `value`: thamani ya kitufe kilichobonyezwa (`single`, au `nil`) au orodha ya thamani (`multiple`). Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akibonyeza kitufe: `%{"id" => id, "value" => value}`.
- `target`: `phx-target` ya `on_change`.
- `label`: jina la kikundi kwa teknolojia saidizi (`aria-label`), kama "Muundo wa maandishi".
- `variant`: `default`: vitufe vya kawaida. `outline`: vitufe vyenye mpaka vilivyounganishwa kuwa upau mmoja.
- `size`: ukubwa wa vitufe: `default`, `sm` au `lg`.
- `disabled`: hakuna kitufe kinachoweza kubonyezwa. Vinabaki kufikiwa kwa kitovu.
- `class`: madarasa ya ziada kwenye kikundi.
- `rest`: sifa nyingine kwenye kifuniko.
- `item`: kitufe kimoja cha kuwasha, chenye `value`, na `label`, `icon`, `disabled` na `class` ukipenda. Maudhui yake ni maandishi yake.

## Kibodi

Mtindo: Toolbar

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huingiza kitovu kwenye kikundi, kwenye kitufe cha kwanza kilichobonyezwa (au kitufe cha kwanza), na hukitoa |
| `ArrowRight`, `ArrowLeft` | Huhamishia kitovu kwenye kitufe kinachofuata au kilichotangulia, bila kukibonyeza. Kitovu huzunguka pande zote mbili |
| `Home`, `End` | Huhamishia kitovu kwenye kitufe cha kwanza au cha mwisho |
| `Enter`, `Space` | Hubonyeza au huachilia kitufe chenye kitovu |
