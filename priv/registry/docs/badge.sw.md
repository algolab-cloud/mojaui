Lebo ndogo inayoweka alama kwenye kitu: idadi, kundi, neno la hali.

HTML tu, hakuna JavaScript. Inatoa `<span>`, au kiungo ukiweka `navigate`, `patch` au `href`, na madarasa yale yale. Aina ni za shadcn/ui new-york v4, lakini pembe zake ni `rounded-sm` (6 px kwa `--radius` ya kawaida), si duara kama huko, kwa hiyo zinafuata pembe za mandhari yako.

```heex
<.badge>Mpya</.badge>
<.badge variant="secondary">Rasimu</.badge>
<.badge variant="destructive">Imechelewa</.badge>
<.badge variant="outline"><.icon name="circle-check" />Imethibitishwa</.badge>
<.badge navigate="/payments?filter=late">Zilizochelewa</.badge>
```

Beji haina rangi zake kwa hali za bidhaa. Neno kama "imelipwa" au "inasubiri" ni `variant` ya kawaida lenye maandishi yako, ili maktaba ibaki bila msamiati wa bidhaa yoyote. Beji iliyo kiungo inapata kitovu cha kibodi na muhtasari wa kitovu wa mandhari; aikoni ndani yake ni `size-3`.

Maandishi yako kwenye mstari wenye urefu sawa na herufi (`text-xs`, px 16), bila sanduku la kukata lililo bana kuliko hilo, kwa hiyo mikia ya herufi kama g, j, p, q na y haikatwi kamwe.

## Sifa

- `variant`: mwonekano: `default`, `secondary`, `destructive`, `outline`, `ghost` au `link`.
- `navigate`: unatoa kiungo kinachohamia LiveView mpya.
- `patch`: unatoa kiungo kinachosasisha LiveView ya sasa.
- `href`: unatoa kiungo cha kawaida.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye `span` au kiungo: `id`, `title`, `aria-*`, `phx-*`.
- `inner_block`: maandishi ya beji.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Beji iliyo kiungo hufikiwa kwa `Tab` na kufuatwa kwa `Enter`.
