Kisanduku kinachoshikilia uwiano wa upana na urefu, kwa picha, video au ramani.

Daraja A: maandishi ya HTML tu, hakuna JavaScript. Kinaweka sifa ya CSS `aspect-ratio` kwenye kizuizi chenye upana wa mzazi wake, kwa hiyo urefu unafuata upana. Hakuna kinachopimwa kwenye kivinjari.

```heex
<.aspect_ratio ratio="16/9" class="overflow-hidden rounded-lg bg-muted">
  <img src={@cover} alt={@title} class="size-full object-cover" />
</.aspect_ratio>
```

`ratio` ni upana na urefu ulioandikwa `"16/9"`, `"4/3"` au `"1/1"`, au nambari moja (`"1.5"`, `1.5`). Kitu kingine chochote kinatoa `ArgumentError`, kwa sababu thamani inaingia kwenye sifa ya `style`. Maudhui hayapimwi kwa ajili yako: mpe picha `size-full` na `object-cover`, au `object-contain` ili ionekane yote.

## Sifa

- `ratio`: upana na urefu kama `"16/9"`, au nambari moja kama `"1.5"` au `1.5`.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele cha nje.
- `inner_block`: maudhui ya kisanduku.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
