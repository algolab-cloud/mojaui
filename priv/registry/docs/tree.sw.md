Orodha yenye ngazi ambayo matawi yake hufunguka na kufungwa, kwa chaguo moja, kadhaa au viungo.

Kimejengwa juu ya mti wa UI SDK (`import "moja_ui/tree"`). Inabaki hai, ili seva iweze kuongeza vitu kwenye tawi. Hook iliyo ndani ya kijenzi (`phx-hook=".Tree"`) hulinganisha sehemu za fomu na matawi ambayo seva imeweka alama au kufungua.

```heex
<.tree id="folders" label="Folda" items={@folders} value={@folder} on_change="pick" />
```

## Vitu

`items` ni orodha ya ramani (funguo za atomu au maneno): `value` (ya kipekee) na `label`; `children` kwa tawi; `lazy: true` badala ya `children` kwa tawi ambalo seva hutuma vitu vyake linapofunguliwa; `failed` upakiaji ukishindikana; `disabled`, `icon`; na `navigate`, `patch` au `href` kwa `choice="none"`.

## Chaguo na thamani

`choice="single"` huchagua kitu kimoja: `value` ni thamani yake. `choice="multiple"` huipa kila kitu kisanduku: `value` ni orodha ya majani yaliyochaguliwa; kuchagua tawi huchagua vyote vilivyo ndani, na tawi lenye baadhi tu huonyesha mstari. `choice="none"` ni ya urambazaji: `value` huweka alama kwenye ukurasa wa sasa.

`on_change` inapokea `%{"id" => id, "value" => value}`. Ukiwa na `name` au `field`, thamani pia huingia kwenye sehemu zilizofichwa, ili `phx-change` na kutuma fomu viitume; zikiwa kadhaa jina huishia na `[]`, na kutochagua chochote hutuma neno tupu moja.

## Matawi yaliyofunguliwa na upakiaji

`open` huorodhesha matawi yaliyofunguliwa. Iache ili kivinjari kikumbuke; itoe, pamoja na `on_open_change`, seva ikiyamiliki. Tawi la `lazy` hutuma `on_load` linapofunguliwa mara ya kwanza. Jibu kwa kuweka `children` kwenye kitu hicho. Ikishindikana weka `failed`. Baada ya sekunde kumi bila jibu huhesabiwa kuwa imeshindikana.

`guides` huchora mstari chini ya kila tawi lililofunguliwa. `size="sm"` hupunguza kimo cha mistari, kwa paneli ya pembeni. Ukiwa na `animate` vitu vya tawi huingia linapofunguka.

## Sifa

- `id`: inahitajika isipokuwa `field` imetolewa.
- `label`: jina la mti kwa teknolojia saidizi.
- `items`: vitu vyenye ngazi.
- `choice`: `single`, `multiple` (visanduku) au `none` (urambazaji).
- `value`: thamani iliyochaguliwa, au orodha ya zilizowekwa alama.
- `open`: matawi yaliyofunguliwa, seva inapoyatunza.
- `name`: jina ambalo thamani hutumwa nalo. Ukiwa na `field` hutoka humo.
- `field`: sehemu ya fomu. Hutoa `id`, jina, thamani na hali ya hitilafu.
- `disabled`: mti wote umezimwa.
- `invalid`: una hitilafu.
- `on_change`: jina la tukio au `%JS{}` la thamani mpya.
- `on_open_change`: la matawi yaliyofunguliwa.
- `on_load`: la kupakia tawi.
- `target`: `phx-target` ya matukio.
- `guides`: huchora mstari chini ya kila tawi lililofunguliwa.
- `size`: `sm`: mistari ya 28 px, kwa paneli ya pembeni. Kwenye simu hubaki na kimo chake.
- `animate`: vitu vya tawi huingia linapofunguka.
- `class`: madarasa ya ziada kwenye mti.
- `rest`: sifa nyingine kwenye kifuniko. `aria-describedby` huenda kwenye mti.

## Kibodi

Mtindo: Tree View

| Kitufe | Kitendo |
| --- | --- |
| `ArrowDown`, `ArrowUp` | Husogea kwenye kitu kinachofuata au kilichotangulia kinachoonekana |
| `ArrowRight` | Hufungua tawi, au huingia kwenye kitu chake cha kwanza (kushoto kwa maandishi ya kulia kwenda kushoto) |
| `ArrowLeft` | Hufunga tawi, au hurudi kwa mzazi wake (kulia kwa maandishi ya kulia kwenda kushoto) |
| `Home`, `End` | Husogea kwenye kitu cha kwanza au cha mwisho kinachoonekana |
| `*` | Hufungua matawi yote yaliyo ngazi moja na kitu hiki |
| `Enter` | Huchagua kitu, au hufuata kiungo chake |
| `Space` | Huweka au huondoa alama kwenye kisanduku, au huchagua |
| Herufi | Husogea kwenye kitu kinachofuata ambacho jina lake linaanza na ulichoandika |
