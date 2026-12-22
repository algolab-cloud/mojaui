Saa inayoandikwa sehemu kwa sehemu: saa, dakika na, kwa mfumo wa saa 12, AM au PM.

Daraja B: HTML pamoja na hook yetu (`.Segments`) iliyo ndani ya faili ya kijenzi, bila UI SDK. Kila sehemu ni kisanduku kidogo cha maandishi chenye mtindo wa APG wa Spin Button, na sehemu zote ziko ndani ya kisanduku kimoja chenye umbo la `input`.

```heex
<.field :let={c} field={@form[:opens_at]} label="Tunafungua saa">
  <.time_input {c} min="08:00" max="18:00" minute_step={15} />
</.field>
```

`hour_cycle="24"` (chaguo-msingi) au `"12"` huchagua mfumo wa saa. Thamani huwa `"HH:MM"` ya saa 24 kila wakati.

Seva hupokea thamani kupitia `<input hidden>` yenye jina la uga, kwa hiyo `phx-change` na kutuma fomu huipokea. Saa isiyokamilika, au iliyo mapema kuliko `min` au baada ya `max`, hutumwa kama `""`; kijenzi hueleza tatizo chini ya kisanduku na fomu haitumwi nayo.

Kisanduku ni kundi linalopewa jina na `"<id>-label"` (lebo ya `<.field>` au sifa ya `label`). Sehemu ya kwanza ina `id` unayotoa. `value` hufika kupitia `data-moja-value` bila tukio, na alichoandika mtu hubaki seva inaposasisha ukurasa.

## Sifa

### time_input

- `id`: id ya sehemu ya kwanza. Inahitajika kama hakuna `field`.
- `field`: uga wa fomu, unatoa id, jina, thamani na makosa.
- `name`: jina ambalo thamani hutumwa nalo.
- `value`: saa, `"14:30"` au `Time`; `nil` kama hakuna.
- `hour_cycle`: mfumo wa saa ambao sehemu zinaonyesha.
- `minute_step`: dakika ambazo mshale mmoja husogeza, 1 hadi 30. Dakika iliyoandikwa husogezwa hadi hatua iliyo karibu.
- `min`: saa ya mapema kabisa.
- `max`: saa ya mwisho kabisa.
- `size`: `default` au `sm`.
- `disabled`: huzima sehemu zote.
- `required`: sehemu lazima zijazwe.
- `label`: jina la kundi pale ambapo hakuna lebo inayoonekana.
- `class`: huunganishwa na madarasa ya kisanduku.
- `rest`: sifa nyingine za kipengele cha nje.

## Kibodi

Mtindo: Spin Button

| Kitufe | Kitendo |
| --- | --- |
| `ArrowUp`, `ArrowDown` | Huongeza au hupunguza sehemu kwa hatua moja, ikizunguka mwishoni |
| `ArrowLeft`, `ArrowRight` | Huhamia sehemu iliyotangulia au inayofuata |
| `Home`, `End` | Huweka thamani ya chini au ya juu ya sehemu |
| `0` to `9` | Huandika sehemu, kisha huendelea ikikamilika |
| `A`, `P` | Kwa mfumo wa saa 12: AM au PM |
| `:` | Huhamia sehemu inayofuata |
| `Backspace` | Hufuta tarakimu ya mwisho; kwenye sehemu tupu, hurudi nyuma |
| `Delete` | Hufuta sehemu |
| `Tab` | Huhamia sehemu inayofuata, kisha kwingine |
