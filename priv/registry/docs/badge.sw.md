Lebo ndogo inayoweka alama kwenye kitu: idadi, kundi, neno la hali.

HTML tu, hakuna JavaScript. Inatoa `<span>`, au kiungo ukiweka `navigate`, `patch` au `href`, na madarasa yale yale. Aina ni za shadcn/ui new-york v4, lakini pembe zake ni `rounded-sm` (6 px kwa `--radius` ya kawaida), si duara kama huko, kwa hiyo zinafuata pembe za mandhari yako.

```heex
<.badge>Mpya</.badge>
<.badge variant="secondary">Rasimu</.badge>
<.badge variant="destructive">Imechelewa</.badge>
<.badge variant="outline"><.icon name="circle-check" />Imethibitishwa</.badge>
<.badge navigate="/payments?filter=late">Zilizochelewa</.badge>
```

`success`, `warning`, `info` na `destructive-soft` ni rangi hafifu yenye ikoni ya rangi, na maandishi yana rangi ya ukurasa, kwa hiyo yanasomeka kwenye mwanga na giza. Zinataja hali ya kitu, si kitu chenyewe: wewe ndiye unayesema hali yako ipi ni `success`. Beji iliyo kiungo inapata kitovu cha kibodi na muhtasari wa kitovu wa mandhari; aikoni ndani yake ni `size-3`.

Maandishi yako kwenye mstari wenye urefu sawa na herufi (`text-xs`, px 16), bila sanduku la kukata lililo bana kuliko hilo, kwa hiyo mikia ya herufi kama g, j, p, q na y haikatwi kamwe.

`hover="grow"` huacha beji ambayo ni kiungo ikue kidogo chini ya kielekezi na kwa kitovu cha kibodi. Beji ambayo ni lebo tu haibonyezwi, kwa hiyo huko inatoa kosa.

## Sifa

- `variant`: mwonekano: `default`, `secondary`, `destructive`, `outline`, `ghost`, `link`, au rangi hafifu za hali: `success`, `warning`, `info` na `destructive-soft`.
- `dot`: nukta kabla ya maandishi: `none`, `still` au `pulse` (inayopiga).
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `hover`: `none` au `grow`: beji ambayo ni kiungo inakua kidogo.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `span` au kiungo: `id`, `title`, `aria-*`, `phx-*`.
- `inner_block`: maandishi ya beji.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Beji iliyo kiungo hufikiwa kwa `Tab` na kufuatwa kwa `Enter`.
