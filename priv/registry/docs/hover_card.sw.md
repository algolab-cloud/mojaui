Muhtasari wa kile kiungo kinachoelekea, kama wasifu wa mtu, kwa anayeweka kiashiria juu ya kiungo au anayefika kwake kwa Tab.

Kimejengwa juu ya `ui-hover-card` ya UI SDK. Maumbo na madarasa ni ya shadcn/ui new-york v4.

```heex
<.hover_card id="author-card">
  <.hover_card_trigger>
    <.link navigate="/people/amani">@amani</.link>
  </.hover_card_trigger>
  <.hover_card_content>
    <p class="text-sm font-semibold">Amani Mushi</p>
    <p class="text-sm">Husanifu fomu na huandika kuzihusu.</p>
  </.hover_card_content>
</.hover_card>
```

`hover_card_trigger` inafunika kiungo chako, ambacho kinabaki kiungo: ukikibonyeza kinakupeleka. Kadi hufunguka kiashiria kikikaa juu ya kiungo kwa ms `delay`, au kitovu kikikaa juu yake kwa muda huo, na hufungwa ms `close_delay` baada ya kiashiria kuondoka kwenye kiungo na kadi. Kiashiria kinaweza kuvuka pengo hadi kwenye kadi bila kuifunga. `Escape` huifunga na kuacha kitovu kwenye kiungo.

Kadi hukaa chini ya kiungo (`side="bottom"`), ukingo wake wa mwanzo ukijipanga na ule wa kiungo (`align="start"`), pikseli 4 mbali (`side_offset`).

Kifuniko kina `phx-update="ignore"`, kwa hiyo sasisho halifuti kamwe kile UI SDK iliandika. Seva ikibadilisha kilicho ndani, `id` ya kifuniko hubeba alama fupi ya maudhui, kwa hiyo LiveView huiweka upya. Kipengele chenyewe kinabaki na `id={@id}`, kwa hiyo `MojaUI.JS.open("#author-card")` na majaribio hutumia `id` uliyoandika.

Kadi ya kuelea huongeza muhtasari tu. Skrini za kugusa hazina kuelea, na kisoma skrini huenda kisiifungue kamwe, kwa hiyo kila kilicho ndani yake kiwe pia kwenye ukurasa ambao kiungo kinaelekea. Tumia kidirisha (popover) kwa maudhui ambayo mtu lazima ayafikie.

`size` kwenye maudhui ni upana na nafasi yake: `sm` kwa mstari mmoja au miwili, `default`, au `lg` kwa wasifu wenye picha.

## Sifa

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

### hover_card

- `id`: `id` ya kadi. Kipengele kinaibaki nayo; kifuniko huongeza alama.
- `open`: kama kadi iko wazi. Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `delay`: milisekunde ambazo kiashiria hukaa juu ya kiungo, au kitovu hukaa juu yake, kabla kadi haijafunguka (700 kama shadcn).
- `close_delay`: milisekunde kabla kadi haijafungwa baada ya kiashiria kuondoka kwenye kiungo na kadi.
- `class`: madarasa ya ziada kwenye kifuniko, baada ya `inline-flex`.
- `rest`: sifa nyingine kwenye kifuniko.
- `inner_block`: `hover_card_trigger` na `hover_card_content`.

### hover_card_trigger

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kiungo chako (`<.link>` au `<a href>`), kinachobaki kiungo.

### hover_card_content

- `side`: ukingo wa kiungo ambapo hufunguka. Hugeukia upande mwingine pasipo nafasi.
- `align`: jinsi inavyojipanga na kiungo kwenye ukingo huo. `start` na `end` hufuata `dir`.
- `size`: upana na nafasi ya ndani: `sm` (13rem), `default` (16rem) au `lg` (20rem).
- `side_offset`: pikseli kati ya kiungo na kadi.
- `align_offset`: huisogeza kando ya ukingo huo, kwa px.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kadi, na yako yanashinda (`w-80`).
- `rest`: sifa nyingine.
- `inner_block`: maudhui ya kadi.

## Kibodi

Mtindo: hakuna

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Kwenye kiungo: hufungua kadi baada ya `delay`. Kadi ikiwa wazi: huingia ndani yake |
| `Enter` | Hufuata kiungo |
| `Escape` | Hufunga kadi. Kitovu kinabaki kwenye kiungo |
