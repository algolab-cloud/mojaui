Pete inayozunguka inayoonyesha kuwa kitu kinapakiwa.

Daraja A: HTML tu, hakuna JavaScript. Ni aikoni ya Lucide `loader-circle` yenye `animate-spin`, na ni eneo la tangazo: `role="status"` yenye jina, kwa hiyo kisoma-skrini kinatangaza "Inapakia" (kwa Kiingereza, "Loading") linapotokea.

```heex
<.spinner />
<.spinner size="lg" />
<.spinner label="Inahifadhi" />
<.spinner class="text-muted-foreground" />
```

`label` ni jina linalosomwa, na kwa kawaida ni neno lililotafsiriwa la "Inapakia". Sema kinachopakiwa pale unapoweza ("Inahifadhi", "Inatafuta").

Ukubwa ni `sm` (`size-3`), `default` (`size-4`), `lg` (`size-6`) na `xl` (`size-8`). Pete inachukua rangi ya maandishi yanayoizunguka. Chini ya `prefers-reduced-motion` pete inaacha kuzunguka; inabaki kwenye skrini, na jukumu la hali bado linaeleza teknolojia saidizi kinachoendelea.

## Sifa

- `size`: ukubwa: `sm`, `default`, `lg` au `xl`.
- `label`: jina linalosomwa. Kwa kawaida ni neno lililotafsiriwa la "Inapakia".
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye aikoni.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
