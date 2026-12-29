Swichi inayowasha au kuzima mpangilio mmoja.

HTML tu, hakuna JavaScript. Inatoa `<input type="checkbox" role="switch">` asilia, kwa hiyo `Space` inaibadilisha, fomu inaituma, na kisoma-skrini kinatangaza "swichi, imewashwa" au "swichi, imezimwa". Njia ni input yenyewe (`appearance-none`, `rounded-full`) na kitovu ni ndugu yake ambacho CSS inakisogeza input ikiwa `:checked`.

Umbo ni la shadcn: `h-[1.15rem] w-8` (`size="sm"`: `h-3.5 w-6`), `bg-primary` ikiwa imewashwa na `bg-input` ikiwa imezimwa. Kitovu kinasogea upande mwingine katika `dir="rtl"`.

Ukiweka `field={@form[:notifications]}`, id, jina na hali vinatoka kwenye uga wa fomu. Swichi ni uga wa kweli/siyo kweli, kwa hiyo inatuma `"false"` kutoka kwa input iliyofichwa kwanza, kama `<.input type="checkbox">` ya Phoenix. Ndani ya `<.field>` lebo, maelezo na maandishi ya kosa vinaunganishwa kwa ajili yako:

```heex
<.field :let={c} field={@form[:notifications]} label="Arifa" orientation="horizontal">
  <.switch {c} />
</.field>
```

`checked` ndiyo hali. Isipowekwa, `value` inasomwa kama thamani ya fomu: `true` na `"true"` vinaiwasha swichi.

Swichi isiyo na maandishi yanayoonekana karibu nayo inahitaji jina: `<.label for={id}>`, `<.field>`, au `aria-label` kwenye sifa.

## Sifa

- `id`: id ya swichi. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: thamani ya fomu: `true` au `"true"` inaiwasha swichi. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:notifications]`. Unatoa id, jina, hali na `aria-invalid`.
- `checked`: hali. Ikiwa `nil`, inasomwa kutoka `value`.
- `size`: `sm`, `default` au `lg`.
- `hidden_input`: tuma `"false"` kutoka kwa input iliyofichwa swichi ikiwa imezimwa, kama Phoenix inavyofanya.
- `disabled`: inazima swichi.
- `on_icon`, `off_icon`: aikoni kwenye kitufe kinapowashwa na kinapozimwa, kama `check` na `x`.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwenye `input`.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `aria-*` (kama `aria-label`), `phx-*`.

## Kibodi

Mtindo: Switch

| Kitufe | Kitendo |
| --- | --- |
| `Space` | Huiwasha au kuizima swichi |
