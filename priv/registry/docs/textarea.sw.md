Sehemu ya kuandika ya mistari mingi.

Daraja A: HTML tu, hakuna JavaScript. Inatoa `<textarea>` asilia, kwa hiyo uhariri wa maandishi, ukaguzi wa tahajia, kubadilisha ukubwa na vitufe vya kivinjari vyote vinafanya kazi. Haitaji mtindo wa APG.

Umbo ni la shadcn: `min-h-16 w-full rounded-md border border-input bg-transparent px-3 py-2 shadow-xs`, lenye mpaka, pembe na nafasi sawa na `input`. Inakua pamoja na maandishi yake (`field-sizing-content`) kwenye vivinjari vinavyoliunga mkono (Chrome na Edge 123 na baadaye) na inabaki na `rows` zake kwingineko.

Ukiweka `field={@form[:bio]}`, id, jina na thamani vinatoka kwenye uga wa fomu. Uga ukiwa umetumika na una makosa, sehemu ya kuandika inapata `aria-invalid="true"` na mpaka wa rangi ya hatari. Ndani ya `<.field>` lebo, maelezo na maandishi ya kosa vinaunganishwa kwa ajili yako:

```heex
<.field :let={c} field={@form[:bio]} label="Wasifu">
  <.textarea {c} rows="4" />
</.field>
```

Sehemu ya kuandika peke yake inahitaji jina kwa teknolojia saidizi: `<.label for={id}>`, au `aria-label` kwenye sifa.

Kihesabu cha herufi kinahitaji seva: kivinjari kinaiambia kilichoandikwa kupitia `phx-change`, nayo inachora hesabu. Tazama mfano wa "Pamoja na kihesabu", ambao pia unaweka `maxlength` ili kivinjari kisimame kuandika kwenye kikomo.

Kitovu cha kibodi: uga wa maandishi unabaki na `outline-none` na unachora duara la ndani la 1.5 px kwa rangi kamili ya `--ring`, kama `input`, badala ya duara la shadcn la 3 px lenye uwazi wa nusu, ambalo halifikii utofautishaji wa 3:1 ambao WCAG inataka kwa kiashiria cha kitovu.

## Sifa

- `id`: id ya kidhibiti. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: maandishi ya sasa. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:bio]`. Unatoa id, jina, thamani na `aria-invalid`.
- `disabled`: inazima sehemu ya kuandika.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `textarea`: `rows`, `maxlength`, `placeholder`, `aria-*` (kama `aria-describedby`), `phx-*`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Vitufe vya kuhariri maandishi vya kivinjari vinatumika.
