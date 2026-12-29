Safu ya nyota za kutoa alama, au za kuionyesha.

HTML pamoja na hook (`.Rating`), bila UI SDK. Nyota ni vitufe vya redio vya kivinjari, kwa hiyo kivinjari hushughulikia kibodi, fomu na mpangilio wa kulia kwenda kushoto; hook hutunza tu nyota iliyochaguliwa seva inapobadilisha ukurasa.

```heex
<.field :let={c} field={@form[:score]} label="Alama yako">
  <.rating {c} clearable aria-labelledby={"#{c.id}-label"} />
</.field>

<.rating value={4.5} readonly label="Wastani" />
```

## Kutoa alama

Nyota huanzia 1 hadi `max` (chaguo-msingi `5`), na nyota iliyochaguliwa pamoja na zilizoitangulia hujazwa. Kwa `clearable`, kitufe chenye msalaba hufuata nyota mara moja inapochaguliwa; hurudisha thamani kuwa tupu. Fomu hupokea jina kila wakati, likiwa na `""` kama hakuna kilichochaguliwa.

Nyota iliyochaguliwa hubaki baada ya mabadiliko kutoka kwa seva, hata kwenye fomu inayotumwa kwa kitufe tu. Hubadilishwa thamani ya seva ikiwa imebadilika tangu mara ya mwisho, na hilo halitumi tukio.

## Kuonyesha alama

Kwa `readonly` ni picha yenye jina, kama "Wastani: 4.5 kati ya 5". Thamani hukadiriwa kwa nusu nyota iliyo karibu. Ikiwa na `name`, thamani bado hutumwa na fomu.

Kikundi cha kutoa alama kinahitaji jina: `label`, au `aria-labelledby`.

## Sifa

### rating

- `id`: inahitajika kutoa alama, isipokuwa `field` imetolewa. Id za nyota hutokana nayo.
- `name`: jina ambalo namba hutumwa nalo. Ukiweka `field`, linatoka kwenye uga.
- `value`: alama: namba, `Decimal`, maandishi, au `nil`. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:score]`. Unatoa id, jina, thamani na `aria-invalid`.
- `max`: idadi ya nyota.
- `readonly`: huonyesha alama, kwa nusu nyota.
- `clearable`: huongeza kitufe cha kufuta alama.
- `disabled`: huzima nyota zote.
- `size`: ukubwa wa nyota: `default` ni px 20, `sm` ni px 16.
- `label`: jina linalosomwa. Wakati wa kutoa alama linaweza kuwa `aria-labelledby`.
- `icon`: umbo: `star`, au aikoni nyingine kama `heart`.
- `class`: huunganishwa na madarasa ya msingi.
- `rest`: sifa zinazopelekwa kwenye mzizi: `aria-*`, `phx-*`.

## Kibodi

Mtindo: Radio Group

| Kitufe | Kitendo |
| --- | --- |
| `Tab`, `Shift+Tab` | Huhamisha mkazo kwenye nyota iliyochaguliwa (au ya kwanza), na kutoka |
| `ArrowRight`, `ArrowDown` | Huhamia nyota inayofuata na kuichagua |
| `ArrowLeft`, `ArrowUp` | Huhamia nyota iliyotangulia na kuichagua |
| `Space` | Huchagua nyota yenye mkazo ikiwa hakuna iliyochaguliwa |
