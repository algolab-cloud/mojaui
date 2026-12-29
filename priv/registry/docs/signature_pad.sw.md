Sehemu inayosainiwa kwa kidole, kalamu au kipanya.

Ni markup na hook ndogo ya ndani. Mstari unachorwa kama njia ya SVG ambayo upana wake unafuata mkazo wa kalamu, au kasi ya kidole au kipanya.

```heex
<.field :let={c} field={@form[:signature]} label="Sahihi">
  <.signature_pad {c} />
</.field>
```

Ni sehemu ya fomu: `phx-change` inaendeshwa mstari unapoisha, na kutuma fomu kunapeleka wino kwa jina la `name`. Sehemu nzima ni thamani moja, tupu hadi mtu asaini.

## Seva inapata nini

Kwa `format="path"`, ambayo ndiyo ya kawaida, thamani ni `d` ya njia ya SVG katika kisanduku cha 600 kwa 200, bila kujali ukubwa kwenye skrini. Ni fupi, inabaki safi ikichapishwa, na `signature/1` inaionyesha tena:

```heex
<.signature value={@contract.signature} label="Imesainiwa na mpangaji" />
```

Kwa `format="png"` thamani ni anwani ya `data:image/png;base64,…`: wino mweusi bila rangi ya nyuma, pikseli 1200 kwa 400, kwa programu inayotaka picha. Picha haina mistari, kwa hiyo iliyotoka kwenye seva inaweza kufutwa lakini si kutenduliwa.

Thamani inatoka kwenye kivinjari, kwa hiyo ikague kabla ya kuihifadhi: `valid?/1` inasema kama ni njia au PNG ya sehemu hii.

## Bila kidole wala kipanya

Si kila mtu anaweza kuchora. Kitufe chini ya sehemu kinaibadilisha kuwa sehemu ya maandishi, ambapo mtu anaandika jina lake kama sahihi yake. Maandishi hayo yanatumwa pamoja na wino, kwa jina lilelile likiwa na `_typed` mwishoni: `contract[signature]` na `contract[signature_typed]`. Isiyotumika ni tupu. Kubali yoyote kati ya hizo. `typed={false}` inaondoa kitufe; hapo toa njia nyingine ya kusaini.

Kwa `field`, sehemu inapata jina lililoandikwa kwenye fomu. Ndani ya `<.field :let={c}>` haioni fomu, kwa hiyo ipe: `typed_value={@form.params["signature_typed"]}`.

## Seva ndiyo inamiliki thamani

Thamani mpya kutoka kwenye seva inachukua nafasi ya wino. Mstari unaoendelea kuchorwa unabaki wakati wa mabadiliko ya ukurasa. Wino ambao seva haijaambiwa, kwenye fomu isiyo na `phx-change`, unabaki pia. Kama seva inaweza kukataa mstari, ongeza `data-moja-controlled`: sehemu inarudi kwenye thamani ya seva ikiwa haikubadilika.

## Sifa

- `id`: inahitajika isipokuwa `field` ipo. Id za sehemu zinatokana nayo.
- `name`: jina ambalo wino unatumwa kwalo. Kwa `field`, linatoka kwake.
- `value`: njia au anwani ya PNG, kama sehemu hii inavyoituma. Kwa `field`, inatoka kwake.
- `field`: sehemu ya fomu, kama `@form[:signature]`. Inatoa id, jina, thamani na `aria-invalid`.
- `format`: kinachotumwa: `d` ya njia ya SVG (`path`), au PNG kama anwani ya `data:` (`png`).
- `typed`: inatoa sehemu ya kuandika jina badala ya kuchora.
- `typed_name`: jina ambalo jina lililoandikwa linatumwa kwalo. Kawaida ni `name` likiwa na `_typed` mwishoni.
- `typed_value`: jina lililoandikwa ambalo seva inalo. Kwa `field`, linatoka kwenye params za fomu.
- `pen`: unene wa mstari: `fine`, `medium` au `broad`.
- `tone`: rangi ya wino kwenye skrini, kutoka kwenye mandhari.
- `guide`: mstari wa kusainia: mstari, mstari wenye msalaba mbele yake, au hakuna.
- `variant`: mwonekano wa kisanduku.
- `size`: upana wa juu zaidi: pikseli 320, 448 au 672, au nafasi yote. Daima ni 3 kwa upana na 1 kwa urefu.
- `controls`: Tendua na Futa kama maneno chini ya kisanduku, au kama ikoni kwenye kona yake.
- `placeholder`: huonekana ikiwa tupu. Kawaida ni "Saini hapa".
- `label`: jina la kisoma skrini. Ndani ya `<.field>`, lebo yake inataja sehemu hii.
- `disabled`: imezimwa.
- `readonly`: inaonyesha sahihi na kuituma, bila njia ya kuibadilisha.
- `on_change`: jina la tukio au `%JS{}` kwa sehemu iliyo nje ya fomu: `%{"id" => id, "value" => value, "typed" => text}`.
- `target`: `phx-target` ya `on_change`.
- `class`: huunganishwa baada ya madarasa ya msingi, kwenye mzizi.
- `rest`: huwekwa kwenye mzizi: `aria-*`, `data-*`.

### signature

- `id`: si lazima.
- `value`: njia au anwani ya PNG iliyotumwa na sehemu ya kusaini.
- `typed`: jina lililoandikwa, huonyeshwa `value` ikiwa tupu.
- `label`: jina la kisoma skrini. Kawaida ni "Sahihi".
- `tone`: rangi ya wino. PNG ni nyeusi, na nyeupe kwenye mandhari ya giza.
- `animate`: wino unatokea kuanzia mwanzo wake unapoonyeshwa.
- `class`: upana wake: `w-48` isipokuwa ukitoa mwingine.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab` | Huenda kwenye Tendua, Futa na kitufe cha kuandika jina |
| `Enter`, `Space` | Hubonyeza kitufe |
| `Ctrl + Z` | Ukiwa kwenye mojawapo ya vitufe: huondoa mstari wa mwisho |
