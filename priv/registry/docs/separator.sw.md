Mstari mwembamba unaotenganisha maudhui, wa mlalo au wima.

HTML tu, hakuna JavaScript. Kitenganishi ni pambo kwa kawaida (`role="none"`): ni mstari wa kuona tu, na kisoma-skrini kinauruka. Weka `decorative={false}` kwa mpaka wenye maana, kama ukingo kati ya makundi mawili ya upau wa zana: kinakuwa `role="separator"` chenye `aria-orientation`.

```heex
<.separator />
<.separator class="my-4" />
<div class="flex h-5 items-center gap-4 text-sm">
  <div>Blogu</div>
  <.separator orientation="vertical" />
  <div>Nyaraka</div>
</div>
<.separator decorative={false} orientation="vertical" />
```

Kitenganishi cha mlalo ni `h-px w-full`; cha wima ni `w-px` na `h-full`, kwa hiyo kinahitaji mzazi mwenye urefu (safu ya flex yenye `h-5`, kwa mfano).

`variant` hubadilisha mstari: `dashed`, `dotted`, au `fade`, unaofifia pande zote mbili. Kikiwa na maudhui, ni mstari wenye maneno ndani yake, mahali unapochagua kwa `align`:

```heex
<.separator>au</.separator>
<.separator align="start" variant="dashed">Zamani</.separator>
```

Maneno ni maandishi ya kawaida na husomwa; mistari iliyo kando yake tu ndiyo pambo. Kitenganishi chenye maneno ni cha mlalo tu.

## Sifa

- `orientation`: `horizontal` (kawaida) au `vertical`.
- `variant`: mstari: `solid` (kawaida), `dashed`, `dotted` au `fade`, unaofifia pande zote mbili.
- `align`: mahali pa maneno: `start`, `center` (kawaida) au `end`.
- `decorative`: pambo tu: `role="none"` (kawaida). Ukiweka `false` kinakuwa `role="separator"` chenye `aria-orientation`.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda.
- `rest`: sifa nyingine zinazopelekwa kwenye kipengele.
- `inner_block`: maneno ndani ya mstari, kama "au". Kwa mlalo tu.

## Kibodi

Mtindo: hakuna

Haina vitufe vyake yenyewe. Haipati kitovu cha kibodi.
