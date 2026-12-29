Sehemu ya kuandika ya mstari mmoja.

HTML tu, hakuna JavaScript. Inatoa `<input>` asilia, kwa hiyo uhariri wa maandishi, ujazaji wa kiotomatiki, ukaguzi na vitufe vya kivinjari vyote vinafanya kazi. Haitaji mtindo wa APG.

`type` ni mojawapo ya aina za maandishi (`text`, `email`, `password`, `number`, `search`, `tel`, `url`, `date`, `time`, `datetime-local`, `file`). Orodha ya kuchagua, kisanduku cha kuteua na uga wa mistari mingi ni vijenzi vyake vyenyewe.

Umbo ni la shadcn: `h-9 w-full rounded-md border border-input bg-transparent px-3 py-1 shadow-xs`, umbo lile lile la kitufe cha orodha ya kuchagua, kwa hiyo vikiwa kwenye safu moja vinalingana. `size="sm"` inatoa `h-8`.

`variant` ni mwonekano wa umbo: `outline` (mpaka, wa kawaida), `filled` (usuli wa kijivu) au `underline` (mstari mmoja chini). `size` ni `sm`, `default` au `lg`. Majina ni yale yale kwenye `input`, `textarea`, `native_select`, `number_input`, `password_input` na `phone_input`, kwa hiyo sehemu za fomu moja zinaweza kufanana.

Ukiweka `field={@form[:email]}`, id, jina na thamani vinatoka kwenye uga wa fomu. Uga ukiwa umetumika na una makosa, kidhibiti kinapata `aria-invalid="true"` na mpaka wa rangi ya hatari. Ndani ya `<.field>` lebo, maelezo na maandishi ya kosa vinaunganishwa kwa ajili yako:

```heex
<.field :let={c} field={@form[:email]} label="Barua pepe">
  <.input {c} type="email" autocomplete="email" />
</.field>
```

Sehemu ya kuandika peke yake inahitaji jina kwa teknolojia saidizi: `<.label for={id}>`, au `aria-label` kwenye sifa.

Kitovu cha kibodi: uga wa maandishi unabaki na `outline-none` na unachora duara la ndani la 1.5 px kwa rangi kamili ya `--ring`, badala ya duara la shadcn la 3 px lenye uwazi wa nusu, ambalo halifikii utofautishaji wa 3:1 ambao WCAG inataka kwa kiashiria cha kitovu.

## Sifa

- `id`: id ya kidhibiti. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: thamani ya sasa. Ukiweka `field`, inatoka kwenye uga. Haitumiki kwa `type="file"`.
- `field`: uga wa fomu, kama `@form[:email]`. Unatoa id, jina, thamani na `aria-invalid`.
- `type`: aina ya sehemu ya kuandika: `text` (kawaida), `email`, `password`, `number`, `search`, `tel`, `url`, `date`, `time`, `datetime-local` au `file`.
- `variant`: mwonekano wa umbo: `outline` ina mpaka, `filled` ina usuli wa kijivu na `underline` ina mstari mmoja chini. Majina ni yale yale kwenye kila sehemu ya maandishi.
- `size`: `default` ni `h-9` (px 36), `sm` ni `h-8` na `lg` ni `h-10`.
- `disabled`: inazima sehemu ya kuandika.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `placeholder`, `autocomplete`, `aria-*` (kama `aria-describedby`), `phx-*`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Vitufe vya kuhariri maandishi vya kivinjari vinatumika.
