Kipimo cha thamani ndani ya wigo unaojulikana: njia ya mviringo yenye kujaza.

HTML tu, hakuna JavaScript. Ni `role="meter"` yenye `aria-valuemin`, `aria-valuemax` na `aria-valuenow`. Tofauti na `progress`, meter huonyesha kiwango (laini zinazotumika, hifadhi iliyotumika), si maendeleo ya kazi.

```heex
<.meter value={10} max={16} label="Njia zinazotumika" show_text />
<.meter value={3} max={3} tone="primary" label="Viti" />
```

`label` inahitajika: meter haina maandishi yake, kwa hiyo inakuwa `aria-label`. Kuchora bila hiyo kunatoa `ArgumentError`.

Kujaza hubadilika kuanzia asilimia 80 ya kikomo (`data-state="warn"`) na kuwa `destructive` kwa asilimia 100 (`data-state="bad"`), bila kujali `tone`. Hali iko pia kwenye kipengele, na `show_text` huandika nambari kando ya njia, kwa hiyo rangi si ishara pekee. Njia na kujaza ni `rounded-full`, nambari ni za upana sawa, na kujaza huanza ukingo wa mwanzo.

## Sifa

- `meter`: `value` (lazima), `max` (lazima), `label` (lazima), `tone` (`neutral`, `primary`), `show_text`, `id`, `class`, `rest`.
- `size`: kimo: `sm`, `default` au `lg`.
- `animate`: upau unajaa kutoka mwanzo unapoonekana mara ya kwanza.

## Kibodi

Mtindo: Meter

Haina vitufe vyake yenyewe. Haipati kitovu.
