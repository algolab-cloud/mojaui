Kishikilia nafasi kinachodunda kinachoshika mahali pa maudhui yanayoendelea kupakiwa.

HTML tu, hakuna JavaScript. Ni `div` tupu yenye ukubwa unaoipa, kwa hiyo inaweza kuwakilisha mstari wa maandishi, picha ya wasifu au kadi nzima.

```heex
<.skeleton class="h-4 w-48" />
<.skeleton class="size-12 rounded-full" />
<div aria-busy="true" class="space-y-2">
  <.skeleton class="h-4 w-full" />
  <.skeleton class="h-4 w-4/5" />
</div>
```

Ni `bg-accent` yenye `animate-pulse` na `rounded-md`. Mdundo unasimama chini ya `prefers-reduced-motion`, na kisanduku kinabaki tuli. Skeleton haina maudhui, kwa hiyo kisoma-skrini hakisomi kitu kwa ajili yake: weka `aria-busy="true"` kwenye eneo linalopakiwa, na useme kwa maneno pale ambapo kusubiri kuna umuhimu (tazama `spinner`).

## Sifa

- `animation`: `pulse`, `wave` (mwanga unapita) au `none`.
- `class`: madarasa ya ziada, yanayoipa ukubwa: `h-4 w-48`, `size-12 rounded-full`. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
