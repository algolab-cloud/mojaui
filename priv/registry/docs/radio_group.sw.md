Kundi la vitufe vya duara ambamo kimoja kinaweza kuchaguliwa.

HTML tu, hakuna JavaScript. Linatoa vipengele asilia vya `<input type="radio">` vyenye `name` moja, ndani ya kipengele chenye `role="radiogroup"`, kwa hiyo kivinjari kinafanya kazi: `Tab` inaingia kwenye kundi kwenye kitufe kilichochaguliwa, vitufe vya mshale vinahamia kwenye kitufe kinachofuata au kilichotangulia na kukichagua, na kundi linatumwa kama thamani moja. Nukta ni `circle` ya Lucide ambayo CSS inaionyesha kitufe kikiwa `:checked`.

Kitufe ni cha shadcn: `size-4 rounded-full border border-input shadow-xs`, chenye nukta iliyojazwa ya `size-2`. `orientation` ni `vertical` (`grid gap-3`) au `horizontal` (safu inayofunga mstari).

```heex
<.radio_group id="plan" name="plan" value="pro" aria-label="Mpango">
  <:item value="free" label="Bure" />
  <:item value="pro" label="Kitaalamu" description="Inalipwa kila mwezi." />
  <:item value="team" label="Timu" disabled />
</.radio_group>
```

Kwa vipengele vinavyohitaji HTML yake yenyewe, tumia kizuizi cha ndani cha kundi. Kinapokea ramani ambayo `radio_group_item/1` inahitaji; isambaze na uongeze `value` na `id` ya kipengele:

```heex
<.radio_group :let={g} id="plan" name="plan" value="pro" aria-label="Mpango">
  <div class="flex items-center gap-3">
    <.radio_group_item {g} value="free" id="plan-free" />
    <.label for="plan-free">Bure</.label>
  </div>
</.radio_group>
```

`variant="card"` inachora kila kipengele kama kadi inayoweza kubonyezwa popote, yenye `icon` ukipenda, na inaonyesha iliyochaguliwa kwa mpaka na usuli wake. Ukiweka `orientation="horizontal"` kadi zinagawana upana na kushuka mstari. `size` ni `sm`, `default` au `lg`.

Ukiweka `field={@form[:plan]}`, id, jina na thamani iliyochaguliwa vinatoka kwenye uga wa fomu. Uga ukiwa umetumika na una makosa, kundi na kila kitufe vinapata `aria-invalid="true"`. Ndani ya `<.field>`, sambaza ramani kwenye kundi, na lipe jina la lebo ya uga, kwa kuwa `<label for>` haiwezi kuelekeza kwenye kundi:

```heex
<.field :let={c} field={@form[:plan]} label="Mpango">
  <.radio_group {c} aria-labelledby={"#{c.id}-label"}>
    <:item value="free" label="Bure" />
  </.radio_group>
</.field>
```

Bila `name`, vitufe vinashiriki `id` ya kundi kama jina lao, kwa hiyo vitufe vya mshale bado vinahamia kati yao.

## Sifa

### radio_group

- `id`: id ya kundi. Inahitajika kama hakuna `field`. Id za vipengele zinatokana nayo.
- `name`: jina ambalo vitufe vinashiriki. Ukiweka `field`, linatoka kwenye uga.
- `value`: thamani iliyochaguliwa (inalinganishwa kama maandishi). Ukiweka `field`, inatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:plan]`. Unatoa id, jina, thamani na `aria-invalid`.
- `orientation`: `vertical` (kawaida) au `horizontal`.
- `variant`: `default`, au `card` inayochora kila `:item` kama kadi inayoweza kubonyezwa popote.
- `size`: kitufe cha px 16 (`default`), px 14 (`sm`) au px 20 (`lg`). Kwenye kadi pia nafasi ya ndani.
- `disabled`: inazima kila kitufe kwenye kundi.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwenye kundi.
- `rest`: sifa nyingine zinazopelekwa kwenye kundi: `aria-label` au `aria-labelledby` (moja inahitajika), `phx-*`.
- `item`: kitufe kimoja pamoja na lebo yake. Sifa: `value` (kinachotumwa kikichaguliwa), `id`, `label`, `description`, `icon` (kwa `variant="card"`), `disabled`, `class`.
- `inner_block`: vipengele vyenye HTML yake. `:let` inapokea ramani ya kusambaza kwenye kila `radio_group_item/1`.

### radio_group_item

- `id`: id ya kitufe.
- `name`: jina ambalo vitufe vya kundi vinashiriki. Linatoka kwenye ramani ya kundi.
- `value`: kinachotumwa kitufe hiki kikichaguliwa.
- `selected`: thamani iliyochaguliwa ya kundi. Kitufe hiki kinateuliwa ikiwa inalingana na `value`.
- `checked`: inabatilisha ulinganisho wa `selected` na `value`.
- `invalid`: inaweka `aria-invalid="true"`. Inatoka kwenye ramani ya kundi.
- `size`: px 16, px 14 au px 20. Inatoka kwenye ramani ya kundi.
- `disabled`: inazima kitufe.
- `class`: madarasa ya ziada. Yanaunganishwa baada ya madarasa ya msingi, kwenye `input`.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `aria-*` (kama `aria-describedby`), `phx-*`.

## Kibodi

Mtindo: Radio Group

| Kitufe | Kitendo |
| --- | --- |
| `Tab`, `Shift+Tab` | Huhamisha kitovu kwenye kundi, kwenye kitufe kilichochaguliwa (au cha kwanza), na kutoka nje |
| `ArrowDown`, `ArrowRight` | Huhamia kwenye kitufe kinachofuata na kukichagua |
| `ArrowUp`, `ArrowLeft` | Huhamia kwenye kitufe kilichotangulia na kukichagua |
| `Space` | Huchagua kitufe chenye kitovu kama hakuna kilichochaguliwa |
