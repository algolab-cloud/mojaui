Maudhui mengi kwenye kisanduku kando ya kitufe chake, kinachofunguliwa kwa kubonyeza: fomu fupi, machaguo, au maelezo ya kitu kinachohusika.

Daraja C: kidirisha cha UI SDK (`import "moja_ui/popover"`). Mkakati: attrs. Maudhui yake yanabaki hai, kwa hiyo fomu na masasisho ya seva ndani yake yanafanya kazi kikiwa wazi (`docs/decisions/M0-01-container-strategy.md`).

```heex
<.popover id="dimensions" open={@editing} on_open_change="editing">
  <.popover_trigger for="dimensions" variant="outline">Fungua kidirisha</.popover_trigger>
  <.popover_content for="dimensions">
    <.popover_header>
      <.popover_title for="dimensions">Vipimo</.popover_title>
      <.popover_description for="dimensions">Weka vipimo vya safu hii.</.popover_description>
    </.popover_header>
    …
  </.popover_content>
</.popover>
```

Kila sehemu inapokea `for`, yaani `id` ya `popover` yake. Vijenzi vya kazi havishirikiani muktadha, na UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu, kwa hiyo kila sehemu inatengeneza `id` yake kutoka kwake: `dimensions-trigger`, `dimensions-content`, `dimensions-title` na kadhalika.

`popover_trigger` inatoa kitufe chake chenyewe, chenye `variant` na `size` za kitufe (`button_variants/1`), ili kitufe kiwe na `id` kutoka kwa seva (`dimensions-trigger-button`). Kitufe kisicho na `id`, UI SDK hukipa `id` yake; sasisho linalofuata hukibadilisha kitufe hicho, na kidirisha kikifungwa kitovu hakiwezi kurudi kwake. `popover_close` inafunika kitufe chako, ambacho hakihitaji `id`.

Maudhui hufunguka chini ya kitufe (`side="bottom"`), ukingo wake wa mwanzo ukijipanga na ule wa kitufe (`align="start"`), pikseli 4 mbali (`side_offset`). Hugeukia upande mwingine pasipo nafasi. `popover_anchor` huweka kipengele kingine cha kujipanga nacho: yape maudhui `anchor`.

`popover_title` si lazima. Ikiwepo, UI SDK inaelekeza `aria-labelledby` ya maudhui kwake, na hilo ndilo jina la kidirisha; `popover_description` inakuwa `aria-describedby`.

## Kufungua na kufunga

- Mtumiaji hukifungua kwa kitufe, na hukifunga kwa kitufe, Escape, kubofya nje, kuhamisha kitovu nje yake, au `popover_close`.
- Seva ndiyo inayomiliki `open`. Ikibadilisha, kidirisha hufunguka au hufungwa bila tukio lolote kurudi kwa seva.
- `MojaUI.JS.open("#dimensions")` na `MojaUI.JS.close("#dimensions")` hukifungua na kukifunga kutoka `phx-click` yoyote, kwenye kivinjari tu: kama mabadiliko ya seva, hayatumi `on_open_change`.
- Mtumiaji akikifungua au kukifunga, `on_open_change` inapokea `%{"id" => "dimensions", "open" => false}`, ili hali ya seva ifuate. Bila `on_open_change` seva haiambiwi.

## Sifa

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.

### popover

- `id`: `id` ya kidirisha. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `open`: kama kidirisha kiko wazi. Seva ndiyo inayokimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `class`: madarasa ya ziada kwenye kifuniko, ambacho ni `display: contents`.
- `rest`: sifa nyingine kwenye kifuniko.
- `inner_block`: sehemu za kidirisha.

### popover_trigger

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `variant`: mwonekano wa kitufe, kama kwenye `button`: `default`, `outline`, `secondary`, `ghost`…
- `size`: ukubwa wa kitufe, kama kwenye `button`.
- `label`: jina la kitufe kwa teknolojia saidizi. Linahitajika kitufe kikionyesha aikoni tu.
- `class`: madarasa ya ziada kwenye kitufe.
- `rest`: sifa nyingine kwenye kitufe.
- `inner_block`: maudhui ya kitufe.

### popover_anchor

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kipengele ambacho maudhui hujipanga nacho badala ya kitufe.

### popover_close

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `id`: kwa kawaida ni `"<for>-close"`. Kila `popover_close` nyingine ndani ya kidirisha kimoja ipewe `id` yake.
- `class`: madarasa ya ziada kwenye sehemu.
- `rest`: sifa nyingine kwenye sehemu.
- `inner_block`: kitufe kimoja (`<.button>` au `<button>`), kinachofunga kidirisha.

### popover_content

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `side`: ukingo wa kitufe ambapo hufunguka. Hugeukia upande mwingine pasipo nafasi.
- `align`: jinsi inavyojipanga na kitufe kwenye ukingo huo. `start` na `end` hufuata `dir`.
- `side_offset`: pikseli kati ya kitufe na maudhui.
- `align_offset`: pikseli inazosogea kando ya ukingo wa kitufe.
- `anchor`: huyaweka maudhui kando ya `popover_anchor` ya kidirisha hicho badala ya kitufe.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda (`w-80`).
- `rest`: sifa nyingine kwenye maudhui.
- `inner_block`: maudhui ya kidirisha.

### popover_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa na maelezo.

### popover_title

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa cha kidirisha.

### popover_description

- `for`: `id` ya `popover` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maelezo ya kidirisha.

## Kibodi

Mtindo: Dialog (non-modal)

| Kitufe | Kitendo |
| --- | --- |
| `Enter` | Kwenye kitufe: hufungua au hufunga kidirisha. Kitovu huhamia kwenye kipengele cha kwanza kinachoweza kulengwa ndani yake |
| `Space` | Kwenye kitufe: hufungua au hufunga kidirisha |
| `Tab` | Hupita ndani ya kidirisha kwa mpangilio; kutoka cha mwisho, huenda kwenye kipengele kilicho baada ya kitufe, na kidirisha hufungwa |
| `Shift + Tab` | Kutoka cha kwanza, hurudi kwenye kitufe |
| `Escape` | Hufunga kidirisha na kurudisha kitovu kwenye kitufe |
