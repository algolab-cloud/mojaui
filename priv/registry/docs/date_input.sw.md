Tarehe inayoandikwa sehemu kwa sehemu, siku kwanza, yenye kalenda pembeni ukitaka.

Daraja C kupitia vilivyomo: sehemu ni zile za `time_input` (hook yetu), na `calendar` huongeza kitufe kinachofungua `calendar` ndani ya `popover`.

```heex
<.field :let={c} field={@form[:born_on]} label="Tarehe ya kuzaliwa">
  <.date_input {c} calendar />
</.field>
```

Mpangilio wa sehemu unafuata lugha ya ukurasa. `order="mdy"` au `"ymd"` huchagua mpangilio kwa uga mmoja.

Seva hupokea tarehe ya ISO (`"2026-12-22"`) kupitia `<input hidden>`. Tarehe isiyokamilika, isiyokuwepo, au iliyo nje ya `min` na `max` hutumwa kama `""`; kijenzi hueleza tatizo chini ya kisanduku na fomu haitumwi nayo. Unaweza pia kubandika tarehe.

Kisanduku ni kundi linalopewa jina na `"<id>-label"`. Sehemu ya kwanza ina `id` unayotoa.

## Sifa

### date_input

- `id`: id ya sehemu ya kwanza. Inahitajika kama hakuna `field`.
- `field`: uga wa fomu, unatoa id, jina, thamani na makosa.
- `name`: jina ambalo thamani hutumwa nalo.
- `value`: tarehe, `"2026-12-22"` au `Date`; `nil` kama hakuna.
- `min`: tarehe ya mapema kabisa.
- `max`: tarehe ya mwisho kabisa.
- `order`: mpangilio wa sehemu. Chaguo-msingi ni wa lugha ya ukurasa, siku kwanza.
- `calendar`: huongeza kitufe cha kufungua kalenda.
- `caption`: kichwa cha kalenda, kama kwenye `calendar`.
- `size`: `default` au `sm`.
- `disabled`: huzima sehemu na kitufe.
- `required`: sehemu lazima zijazwe.
- `label`: jina la kundi pale ambapo hakuna lebo inayoonekana.
- `class`: huunganishwa na madarasa ya kisanduku.
- `rest`: sifa nyingine za kipengele cha nje.

## Kibodi

Mtindo: Spin Button

| Kitufe | Kitendo |
| --- | --- |
| `ArrowUp`, `ArrowDown` | Huongeza au hupunguza sehemu kwa moja, ikizunguka mwishoni |
| `ArrowLeft`, `ArrowRight` | Huhamia sehemu iliyotangulia au inayofuata |
| `Home`, `End` | Huweka thamani ya chini au ya juu ya sehemu |
| `0` to `9` | Huandika sehemu, kisha huendelea ikikamilika |
| `/` | Huhamia sehemu inayofuata |
| `Backspace` | Hufuta tarakimu ya mwisho; kwenye sehemu tupu, hurudi nyuma |
| `Delete` | Hufuta sehemu |
| `Enter`, `Space` | Kwenye kitufe cha kalenda: hufungua kalenda; kwenye siku: huichagua |
| `Escape` | Hufunga kalenda na kurudi kwenye kitufe chake |
