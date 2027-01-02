Emoji zote, za kutafuta au kupitia, kwa maumbo ya kifaa cha mtu mwenyewe.

Hakuna picha inayoletwa kutoka tovuti nyingine: emoji ni maandishi, na kila kifaa kinachora zake. Ambazo kifaa hakiwezi kuzichora zinaachwa. Orodha na majina viko kwenye faili lake, ambalo kichaguzi cha kwanza kinachoonekana kinaliomba. Liongeze kwenye `app.js`:

```js
import "moja_ui/emoji"
```

```heex
<.emoji_picker id="mood" on_select="mood" />
```

`emoji_button/1` ni kitufe kinachokifungua, na `emoji_reactions/1` inaonyesha mitikio ya ujumbe pamoja na idadi zake.

## Kinachotumwa

`on_select` inapata `%{"id" => id, "emoji" => "👋🏽", "name" => "waving hand"}`. Moja ya zako ina `id` yake pia chini ya `"custom"`, na lebo yake kama `"emoji"`. Maandishi yanatoka kwenye kivinjari, kwa hiyo yakague kabla ya kuyahifadhi, kama sehemu nyingine yoyote.

- `into` inaweka emoji kwenye sehemu ya maandishi, mahali kasa ilipo: `into="#message"`. Sehemu hiyo inapata tukio la `input`, kana kwamba imeandikwa.
- `field`, au `name` na `value`, inakifanya kuwa sehemu ya fomu.

## Zako mwenyewe

`custom` inaongeza picha zako, katika kundi la mbele:

```heex
<.emoji_picker id="mood" on_select="mood"
  custom={[%{id: "ship", label: "Ship it", src: ~p"/images/ship.svg", words: ~w(boat go)}]} />
```

## Lugha

Majina na utafutaji viko kwa Kiingereza na Kiswahili, kufuata lugha ya ukurasa au `locale`; lugha nyingine inapata ya Kiingereza. Yanatoka kwenye CLDR ya Unicode.

## Sifa

- `id`: inahitajika isipokuwa `field` imetolewa. `label`: jina kwa kisoma skrini.
- `on_select`, `target`, `into`, `field`, `name`, `value`: emoji inakwenda wapi.
- `groups`: makundi na mpangilio wake. `emojis`: hizi tu, bila makundi.
- `custom`, `custom_label`: picha zako, na jina la kundi lake.
- `quick`: chache za kuanza nazo, katika safu moja yenye kitufe cha kuonyesha zote.
- `recent`: zilizotumika mwisho ngapi zinaonyeshwa; 0 kwa hakuna. Kivinjari hiki kinazitunza.
- `columns`, `size` (`sm`, `default`, `lg`), `grid_class`, `class`: ukubwa.
- `search`, `tabs` (`top`, `bottom`, `none`), `tones`, `preview`: sehemu zipi zipo.
- `locale`: lugha ya majina.
- `rest`: sifa nyingine zinazopelekwa kwenye elementi kuu.

`emoji_button` ina pia `quick`, `keep_open` (inabaki wazi baada ya kuchagua), `picker` (sifa nyingine za kichaguzi), `variant`, `size`, `side` na `align`. `emoji_reactions` inachukua `reactions`, ramani zenye `emoji`, `count`, `mine`, `names` na `src`, pamoja na `on_toggle`, `quick` na `add`.

## Kibodi

Mtindo: gridi

| Kitufe | Kitendo |
|---|---|
| `ArrowDown` | Kwenye utafutaji: unaenda kwenye emoji ya kwanza |
| `Enter` | Kwenye utafutaji: inachukua ya kwanza iliyopatikana |
| `Escape` | Kwenye utafutaji: inaufuta; ukiwa mtupu, inafunga popover inayokizunguka |
| `ArrowLeft`, `ArrowRight`, `ArrowUp`, `ArrowDown` | Inasogea kati ya emoji; juu kutoka safu ya kwanza, kwenye utafutaji |
| `Home`, `End` | Ya kwanza au ya mwisho ya safu |
| `PageUp`, `PageDown` | Safu tano juu au chini |
| `Enter`, `Space` | Inachukua emoji |
| Herufi | Inaendelea na utafutaji |
