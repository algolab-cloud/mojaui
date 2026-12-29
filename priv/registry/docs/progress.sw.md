Upau unaoonyesha kazi imefika wapi, au kwamba inaendelea.

Maandishi ya HTML tu, hakuna JavaScript. Ni `role="progressbar"` yenye `aria-valuemin`, `aria-valuemax` na `aria-valuenow`, kwenye njia (`h-2 rounded-full bg-primary/20`) na kiashiria (`bg-primary`) vya shadcn/ui new-york v4.

```heex
<.progress value={@percent} label="Inapakia picha" />
<.progress value={30} max={50} label="Hatua zilizokamilika" />
<.progress value={nil} label="Inaandaa ripoti" />
```

`label` inahitajika, kwa sababu upau hauna maandishi yake: inakuwa `aria-label`. Kuchora bila hiyo kunatoa `ArgumentError`. Maneno yale yale yakionekana karibu na upau, yarudie kwenye `label`.

`value` ni nambari kutoka `0` hadi `max` (thamani kubwa zaidi inaonyesha upau mzima, ndogo zaidi inaonyesha upau mtupu, na `aria-valuenow` inabanwa vivyo hivyo). Ukiweka `value={nil}` kazi imeanza lakini urefu wake haujulikani: upau ni *usiojulikana muda*, `aria-valuenow` inaachwa, kama ARIA inavyotaka, na kiashiria kinasafiri kwenye njia. Mwendo unasimama chini ya `prefers-reduced-motion`, na kiashiria kinabaki kama kipande tuli.

Kiashiria kina upana wa thamani, kuanzia ukingo wa mwanzo, kwa hiyo kinajaa kutoka kulia katika `dir="rtl"`. shadcn husogeza kiashiria cha upana kamili kwa `translateX`; upana unaleta mwonekano ule ule bila kanuni ya `rtl:`.

## Sifa

- `value`: nambari kutoka 0 hadi `max`, au `nil` kwa upau usiojulikana muda.
- `max`: thamani ambayo upau unakuwa mzima. Juu ya 0.
- `label`: jina la upau kwa teknolojia saidizi (`aria-label`). Inahitajika: upau hauna maandishi yake.
- `size`: kimo: `sm`, `default` au `lg`.
- `tone`: rangi: `primary`, `neutral`, `success` au `destructive`.
- `animate`: upau unajaa kutoka mwanzo unapoonekana mara ya kwanza.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye njia: `id`, `aria-describedby`, `aria-valuetext`.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi. Kisoma-skrini kinasoma jina na asilimia mtumiaji anapofika kwenye upau.
