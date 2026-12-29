Sehemu ya nenosiri yenye kitufe cha kuonyesha na kuficha kinachoandikwa, tahadhari ya Caps Lock na mstari wa hiari wa nguvu.

HTML pamoja na hook yetu (`.PasswordInput`) iliyo ndani ya faili ya kijenzi, bila UI SDK. Hakuna mtindo wa APG kwa hiki. Umbo ni la `input`: `h-9`, `rounded-md`, mpaka wa 1 px. `size="sm"` inatoa `h-8`.

```heex
<.field :let={c} field={@form[:password]} label="Nenosiri">
  <.password_input {c} autocomplete="new-password" strength={@strength} />
</.field>
```

`autocomplete` ni `current-password` usipotoa nyingine.

`variant` ni mwonekano wa umbo: `outline` (mpaka, wa kawaida), `filled` (usuli wa kijivu) au `underline` (mstari mmoja chini). `size` ni `sm`, `default` au `lg`. Majina ni yale yale kwenye `input`, `textarea`, `native_select`, `number_input`, `password_input` na `phone_input`, kwa hiyo sehemu za fomu moja zinaweza kufanana.

## Kuonyesha nenosiri

Kitufe cha mwisho hubadilisha sehemu kati ya kuficha na kuonyesha. Ni kitufe cha kuwasha na kuzima kiitwacho "Onyesha nenosiri", kikibaki kimebonyezwa nenosiri linapoonekana. Sehemu hufichwa tena fomu inapotumwa.

## Nguvu

Seva huhukumu nenosiri na kupitisha `strength`: `0` (hakuna cha kusema), `1` dhaifu, `2` wastani, `3` nzuri au `4` imara. `nil`, ambayo ni chaguo-msingi, haichori mstari. Kiwango huandikwa kwa maneno kando ya mstari, husomwa kinapobadilika na ni sehemu ya maelezo ya sehemu ya kuandika.

`meter` inachora kiwango kama `bars` nne au kama `line` moja inayokua hatua kwa hatua.

## Masharti

`requirements` inaorodhesha kile ambacho nenosiri linapaswa kuwa nacho, na kama kila kimoja kimetimizwa, kama seva ilivyoona: `%{text: "Angalau herufi 8", met: true}`. Lililotimizwa linapata tiki, ambayo inachorwa linapotimizwa. Kila moja linasomwa kama "Limetimizwa" au "Halijatimizwa", na idadi ya yaliyotimizwa inasomwa inapobadilika.

## Caps Lock

Tahadhari huonekana chini ya sehemu inapokuwa na mkazo na Caps Lock imewashwa.

## Seva ndiyo inayomiliki thamani

`value` (au thamani ya uga wa fomu) huandikwa kwenye sehemu kama kwa `input`. Baada ya kiraka nenosiri lililoandikwa hubaki; hubadilishwa tu thamani ya seva inapobadilika.

## Sifa

### password_input

- `id`: id ya sehemu ya kuandika, ili `<label for>` iipe jina. Kipengele cha hook ni `"#{id}-root"`.
- `name`: jina ambalo nenosiri hutumwa nalo. Ukiweka `field`, linatoka kwenye uga.
- `value`: nenosiri ambalo seva inalo. Ukiweka `field`, linatoka kwenye uga.
- `field`: uga wa fomu, kama `@form[:password]`. Unatoa id, jina, thamani na `aria-invalid`.
- `strength`: kiwango ambacho seva inatoa, `0` hadi `4`. `nil` haichori mstari wa nguvu.
- `meter`: jinsi `strength` inavyochorwa: `bars` (nne) au `line` (mstari mmoja unaokua).
- `requirements`: kile ambacho nenosiri linapaswa kuwa nacho: `%{text: "…", met: true}` kwa kila kimoja.
- `variant`: mwonekano wa umbo: `outline` ina mpaka, `filled` ina usuli wa kijivu na `underline` ina mstari mmoja chini. Majina ni yale yale kwenye kila sehemu ya maandishi.
- `size`: `default` ni `h-9` (px 36), `sm` ni `h-8` na `lg` ni `h-10`.
- `disabled`: huzima sehemu na kitufe.
- `class`: huunganishwa na madarasa ya kisanduku, kwa hiyo yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `input`: `placeholder`, `autocomplete`, `aria-*`, `phx-*`.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamia kutoka kwenye sehemu hadi kitufe cha kuonyesha |
| `Enter`, `Space` | Kwenye kitufe, huonyesha au huficha nenosiri |
