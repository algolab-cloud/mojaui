Orodha ya kuchagua ambayo ni `<select>` ya kivinjari chenyewe, iliyochorwa katika umbo la shadcn.

HTML tu, hakuna JavaScript, na njia nyepesi zaidi ya kuchagua chaguo moja kutoka kwenye orodha. Inatoa `<select>` asilia yenye `appearance-none` na `chevron-down` ya Lucide juu ya ukingo wake wa mwisho, kamwe si kishale cha kivinjari. Orodha ya kivinjari chenyewe inafunguka kwa kubofya, na kwenye simu ni kichaguzi cha mfumo. Tumia `select` orodha ikihitaji utafutaji, aikoni au vipengele maalum; tumia hiki orodha asilia ikitosha, fomu ikihitaji kufanya kazi bila skripti, au ukurasa ukihitaji kubaki mdogo.

Umbo ni lile lile la `input` na la kitufe cha `select`: `h-9 w-full rounded-md border border-input bg-transparent px-3 py-2 text-sm shadow-xs`, kwa hiyo vitatu vinalingana kwenye safu moja. `size="sm"` inatoa `h-8`.

Toa chaguo kama `options`, kwa namna ambazo `Phoenix.HTML.Form.options_for_select/2` inakubali: `["Tufaha", "Ndizi"]`, `[{"Tufaha", "apple"}]`, `[Tufaha: "apple"]`, au makundi `[{"Matunda", [{"Tufaha", "apple"}]}]`. `prompt` inaongeza chaguo tupu la kwanza. Au andika `<.native_select_option>` na `<.native_select_optgroup>` kwenye kizuizi cha ndani.

```heex
<.native_select id="fruit" name="fruit" value="banana" options={["Tufaha", "Ndizi"]} />
```

`variant` ni mwonekano wa umbo: `outline` (mpaka, wa kawaida), `filled` (usuli wa kijivu) au `underline` (mstari mmoja chini). `size` ni `sm`, `default` au `lg`. Majina ni yale yale kwenye `input`, `textarea`, `native_select`, `number_input`, `password_input` na `phone_input`, kwa hiyo sehemu za fomu moja zinaweza kufanana.

Ukiweka `field={@form[:fruit]}`, id, jina na thamani iliyochaguliwa vinatoka kwenye uga wa fomu. Uga ukiwa umetumika na una makosa, orodha inapata `aria-invalid="true"` na mpaka wa rangi ya hatari. Ndani ya `<.field>` lebo, maelezo na maandishi ya kosa vinaunganishwa kwa ajili yako:

```heex
<.field :let={c} field={@form[:fruit]} label="Tunda">
  <.native_select {c} options={["Tufaha", "Ndizi"]} />
</.field>
```

`form/3` ya `LiveViewTest` inaweza kuendesha orodha asilia kama inavyoendesha kidhibiti chochote cha fomu.

## Sifa

### native_select

- `id`: id ya orodha. Ukiweka `field`, inachukuliwa kutoka kwenye uga.
- `name`: jina ambalo kivinjari kinatuma. Ukiweka `field`, linatoka kwenye uga.
- `value`: thamani iliyochaguliwa, au orodha yake ukiweka `multiple`. Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:fruit]`. Unatoa id, jina, thamani na `aria-invalid`.
- `options`: kama `Phoenix.HTML.Form.options_for_select/2`: maandishi, `{lebo, thamani}`, orodha ya keyword, au `{kundi, chaguo}`.
- `prompt`: inaongeza chaguo tupu la kwanza lenye maandishi haya, kama "Chagua tunda".
- `variant`: mwonekano wa umbo: `outline` ina mpaka, `filled` ina usuli wa kijivu na `underline` ina mstari mmoja chini. Majina ni yale yale kwenye kila sehemu ya maandishi.
- `size`: `default` ni `h-9` (px 36), `sm` ni `h-8` na `lg` ni `h-10`.
- `multiple`: inaruhusu kuchagua zaidi ya moja.
- `disabled`: inazima orodha.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwenye `select`.
- `wrapper_class`: madarasa ya ziada ya kifuniko.
- `rest`: sifa nyingine zinazopelekwa kwenye `select`: `aria-*` (kama `aria-label`), `phx-*`.
- `inner_block`: `native_select_option/1` na `native_select_optgroup/1`, baada ya `options` zozote.

### native_select_option

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `option`: `value`, `disabled`, `selected`, `label`.
- `inner_block`: maandishi ya chaguo.

### native_select_optgroup

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye `optgroup`: `label`, `disabled`.
- `inner_block`: chaguo za kundi.

## Kibodi

Mtindo: hakuna

Vitufe vya orodha ya kivinjari chenyewe vinatumika: vitufe vya mshale vinabadilisha chaguo lililochaguliwa, `Space` au `Alt+ArrowDown` inafungua orodha, na kuandika herufi kunaruka hadi chaguo linalolingana.
