Zamu moja katika mazungumzo: avata, kichwa, bonge na kifutio vya hiari.

HTML tu, hakuna JavaScript. `align="end"` hugeuza safu hivyo avata
hukaa mwishoni na bonge hufika ukingo wa mwisho — kama ujumbe uliotumwa.
`message_group` hupakia ujumbe mfululizo kutoka upande mmoja karibu zaidi
(`gap-2`). `message_avatar` ni tile ya duara yenye rangi hafifu wakati picha
ya avata inapakia; ujumbe wenye kifutio huiinua (`-translate-y-8`) ili
iendane na bonge, si msingi wa kifutio.

```heex
<.message>
  <.message_avatar><.avatar><.avatar_fallback>AJ</.avatar_fallback></.avatar></.message_avatar>
  <.message_content>
    <.message_header>Amina Juma · 09:41</.message_header>
    <.bubble><.bubble_content>Nipo njiani.</.bubble_content></.bubble>
    <.message_footer>Imepokelewa</.message_footer>
  </.message_content>
</.message>
```

`message_header` na `message_footer` hubeba mzungumzaji, muda na hali kwa
maandiko madogo hafifu; hupoteza pedi zao juu ya bonge ya `variant="ghost"`
na kifutio hujionyesha mwishoni katika ujumbe wa `align="end"`.

## Sifa

- `message_group`: chombo cha ujumbe mfululizo (`id`, `class`, `rest`, `inner_block`).
- `message`: `align` (`start` kawaida, `end`), `animate` (ujumbe mpya unapanda mahali pake), `id`, `class`, `rest`, `inner_block`.
- `message_avatar`: `class`, `rest`, `inner_block` (avata).
- `message_content`: `class`, `rest`, `inner_block`.
- `message_header`: `class`, `rest`, `inner_block`.
- `message_footer`: `class`, `rest`, `inner_block`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Ujumbe haupati kitovu; maudhui ya kuingiliana
ndani ya bonge (kiungo, bonge-kitufe) huhifadhi mpangilio wake wa tab.
