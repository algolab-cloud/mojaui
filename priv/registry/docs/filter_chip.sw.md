Kitufe kinachoonyesha kichujio kimoja na thamani yake, na vichujio vinavyotumika.

Daraja A: maandishi ya HTML tu. `filter_chip/1` ni kidhibiti, kwa hiyo ni kitufe cha `rounded-md` kama vingine, si kidonge. Kina jina, thamani ya sasa ikiwepo na mshale; `active` hukipa mwonekano wa kuchaguliwa. Hakifunguli kitu chenyewe: kiunganishe na `phx-click`, au kiweke ndani ya `dropdown_menu_trigger`.

```heex
<.filter_chip label="Hali" value="Imelipwa" active phx-click="open_status" />
```

`active_filters/1` huonyesha vichujio vinavyotumika kama vitufe vya kuondoa, pamoja na idadi ya matokeo na kiungo cha kufuta. `filters` ni `[{jina, thamani, njia}]`; kila kimoja hubadilisha URL kwenda `njia`. Hakionyeshi kitu kama hakuna kichujio wala `count`.

## Sifa

### filter_chip

- `label`: jina la kichujio.
- `value`: thamani iliyochaguliwa, huonyeshwa baada ya jina.
- `active`: kichujio kimewekwa: mwonekano wa kuchaguliwa.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine zinazopelekwa kwenye kitufe: `phx-click`, `aria-expanded`, `aria-haspopup`.

### active_filters

- `id`: kitambulisho.
- `filters`: `{jina, thamani, njia}` kwa kila kichujio.
- `clear_path`: njia ya kiungo cha "Futa vichujio".
- `count`: idadi ya matokeo.
- `noun`: kinachohesabiwa. Kawaida ni "matokeo".
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: hakuna

Hakuna vitufe vyake. `Tab` huhama kati ya vitufe, `Enter` na `Space` huvibonyeza.
