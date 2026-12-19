Vitufe, sehemu za kuandika na maandishi vilivyounganishwa kuwa kidhibiti kimoja.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Kikundi ni `role="group"` kinachounganisha mipaka na pembe za watoto wake: kila mtoto isipokuwa wa kwanza hupoteza pembe na mpaka wa ukingo wake wa mwanzo, kila mtoto isipokuwa wa mwisho hupoteza pembe ya ukingo wake wa mwisho, kwa hiyo ni pembe za nje tu zinazobaki mviringo.

```heex
<.button_group label="Vitendo vya ukurasa">
  <.button variant="outline">Hifadhi kumbukumbu</.button>
  <.button variant="outline">Ripoti</.button>
  <.button_group_separator />
  <.button variant="outline">Ahirisha</.button>
</.button_group>
```

`orientation="vertical"` huvipanga juu ya kingine. Kikundi ndani ya kikundi hutenganishwa kwa pengo. `<input>` miongoni mwa watoto huchukua upana uliobaki. `dropdown_menu` miongoni mwa watoto nayo huunganishwa: kitufe chake hupoteza pembe na mpaka sawa na cha mtoto wa moja kwa moja.

`label` ni jina la kikundi kwa teknolojia saidizi (`aria-label`); weka moja kila vitufe vinapohitaji muktadha wa pamoja ("Mpangilio wa maandishi").

`button_group_text/1` ni lebo yenye mpaka (kipimo, itifaki) na `button_group_separator/1` ni mstari wa kugawa unaoonekana kati ya vitufe viwili visivyo na mpaka wao wenyewe.

## Sifa

### button_group

- `orientation`: `horizontal` (kawaida) au `vertical`.
- `label`: jina la kikundi kwa teknolojia saidizi (`aria-label`). Inapendekezwa.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine, huwekwa kwenye kikundi.
- `inner_block`: vitufe, sehemu za kuandika na maandishi.

### button_group_text

- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine.
- `inner_block`: maandishi.

### button_group_separator

- `orientation`: mwelekeo wa mstari. Mstari wima uko kati ya vitufe vya kikundi cha mlalo.
- `class`: madarasa ya ziada, yanaunganishwa mwisho.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. Kila kitufe, sehemu ya kuandika na menyu kwenye kikundi huhifadhi vitufe vyake; `Tab` huvipitia kwa mpangilio.
