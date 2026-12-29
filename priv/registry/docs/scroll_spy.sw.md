Orodha ya viungo vya sehemu za ukurasa inayoweka alama kwenye sehemu inayoonekana.

Ni markup na hook ndogo ya ndani.

```heex
<.scroll_spy
  id="contents"
  items={[{"Muhtasari", "overview"}, {"Kodi", "rent"}, {"Matengenezo", "repairs"}]}
/>
…
<section id="rent">…</section>
```

Kila kipengee ni kiungo cha `id` ya sehemu, kwa hiyo kinafanya kazi kabla ya script na bila hiyo. Alama inateleza hadi sehemu inayoonekana, na kiungo kinapata `aria-current="location"`.

Kipengee ni `{label, id}`, au map yenye `:label`, `:id` na `:level`; ngazi ya 2 na 3 zinaingizwa ndani chini ya kipengee kilichotangulia.

Sehemu inahesabiwa kuwa inaonekana juu yake inapopita mstari karibu na juu ya ukurasa. `offset` inasogeza mstari huo, kwa ukurasa wenye kichwa kinachobaki. Kuelekea mwisho wa ukurasa mstari unashuka, ili sehemu fupi za mwisho zipate zamu. Kiungo kilichobonyezwa kinabaki na alama hadi mtu asogeze tena.

Pale kisanduku kinaposogea na si ukurasa, ipe `root` selector yake.

Alama ina mionekano mitatu, `variant`: `line`, `fill` (mstari unajaa hadi sehemu inayoonekana) na `soft` (kisanduku chenye rangi). Kwa `orientation="horizontal"` orodha ni mstari mmoja, unaosogea pembeni ukiwa mrefu na kuweka kiungo chenye alama kionekane.

## Sifa

- `id`: inahitajika na hook.
- `items`: `{label, id}` kwa kila sehemu, au map yenye `:label`, `:id` na `:level` (1 hadi 3).
- `value`: id ya sehemu yenye alama mwanzoni. Kawaida ni ya kwanza.
- `orientation`: wima au mlalo.
- `variant`: alama: mstari kando ya kiungo, mstari unaojaa, au kisanduku nyuma yake.
- `size`: maandishi: pikseli 12, 14 au 16.
- `root`: selector ya kisanduku kinachosogea. Bila hiyo, ni ukurasa.
- `offset`: umbali kutoka juu, kwa pikseli, ambao sehemu inahesabiwa kuonekana.
- `smooth`: kiungo kilichobonyezwa kinasogeza taratibu, isipokuwa mtu ameomba mwendo mdogo. `false` inaruka.
- `title`: mstari juu ya orodha, ambao pia ni jina lake.
- `label`: jina la kisoma skrini pasipo na `title`. Kawaida ni "Kwenye ukurasa huu".
- `on_change`: jina la tukio au `%JS{}`, sehemu nyingine ikionekana: `%{"id" => id, "value" => sehemu}`.
- `target`: `phx-target` ya `on_change`.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
|---|---|
| `Tab` | Hupita kwenye viungo |
| `Enter` | Huenda kwenye sehemu |
