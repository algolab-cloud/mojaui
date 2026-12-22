Kicheza sauti moja: kucheza na kusitisha, mahali, muda, kasi na kupakua.

Daraja B: HTML na hook yetu (`.AudioPlayer`), bila UI SDK. Huchora vidhibiti vyake juu ya `<audio>` ya kawaida.

```heex
<.audio_player id="greeting" src={@url} label="Salamu" />
```

`compact` ni safu kwa orodha: kucheza, jina, mahali na muda. Kicheza kimoja kikianza, vingine vyote kwenye ukurasa husimama. Toa `duration` kwa sekunde pale seva inapoijua. `loading` ni wakati seva bado inatafuta anwani, na `error` ni sauti isiyopatikana, pamoja na `on_retry`. Sauti isiyosomeka inaonyesha hitilafu yake na kitufe cha kujaribu tena. Mabadiliko kutoka seva hayasimamishi sauti inayocheza.

## Sifa

- `id`: kitambulisho; ni lazima.
- `src`: anwani ya sauti.
- `label`: jina la sauti; ni lazima.
- `duration`: urefu kwa sekunde.
- `compact`: safu kwa orodha.
- `download`: `false` bila kupakua, au jina la faili.
- `preload`: kama kwenye `<audio>`.
- `loading`: bado inapakiwa.
- `error`: ujumbe kutoka seva.
- `on_retry`: tukio la kitufe cha kujaribu tena.
- `target`: `phx-target` ya `on_retry`.
- `disabled`: imezimwa.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine za HTML.

## Kibodi

Mtindo: Slider

| Kitufe | Kitendo |
|---|---|
| `Enter`, `Space` | Kwenye kitufe cha kucheza, hucheza au husitisha |
| `ArrowRight`, `ArrowUp` | Kwenye mahali, husogea sekunde tano mbele |
| `ArrowLeft`, `ArrowDown` | Kwenye mahali, husogea sekunde tano nyuma |
| `PageUp`, `PageDown` | Kwenye mahali, husogea sekunde thelathini mbele au nyuma |
| `Home` | Kwenye mahali, huenda mwanzo |
| `End` | Kwenye mahali, huenda mwisho |
