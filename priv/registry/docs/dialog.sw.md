Dirisha linalokaa juu ya ukurasa kwa kazi moja, kama fomu fupi.

Daraja C: dirisha la UI SDK (`import "moja_ui/dialog"`). Mkakati: attrs. Maudhui yake yanabaki hai, kwa hiyo fomu, safu zinazoingia na masasisho ya seva ndani yake yanafanya kazi likiwa wazi (`docs/decisions/M0-01-container-strategy.md`).

```heex
<.dialog id="edit-profile" open={@editing} on_open_change="editing">
  <.dialog_trigger for="edit-profile" variant="outline">Hariri wasifu</.dialog_trigger>
  <.dialog_content for="edit-profile">
    <.dialog_header>
      <.dialog_title for="edit-profile">Hariri wasifu</.dialog_title>
      <.dialog_description for="edit-profile">Hifadhi ukimaliza.</.dialog_description>
    </.dialog_header>
    …
    <.dialog_footer>
      <.dialog_close for="edit-profile"><.button variant="outline">Ghairi</.button></.dialog_close>
      <.button type="submit" form="profile-form">Hifadhi</.button>
    </.dialog_footer>
  </.dialog_content>
</.dialog>
```

Kila sehemu inapokea `for`, yaani `id` ya `dialog` yake. Vijenzi vya kazi havishirikiani muktadha, na UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu, kwa hiyo kila sehemu inatengeneza `id` yake kutoka kwake: `edit-profile-trigger`, `edit-profile-content`, `edit-profile-title` na kadhalika.

`dialog_trigger` inatoa kitufe chake chenyewe, chenye `variant` na `size` za kitufe (`button_variants/1`), ili kitufe kiwe na `id` kutoka kwa seva (`edit-profile-trigger-button`). Kitufe cha kufungua kisicho na `id`, UI SDK hukipa `id` yake; sasisho linalofuata hukibadilisha kitufe hicho, na dirisha likifungwa kitovu hakiwezi kurudi kwake. `dialog_close` inafunika kitufe chako, ambacho hakihitaji `id`.

`dialog_title` inahitajika ndani ya `dialog_content`: UI SDK inaelekeza `aria-labelledby` ya maudhui kwake, na hilo ndilo jina la dirisha. `dialog_description` si lazima, na inakuwa `aria-describedby`.

## Kufungua na kufunga

- Mtumiaji hulifungua kwa kitufe cha kufungua, na hulifunga kwa Escape, kubofya nje ya dirisha, kitufe cha kufunga pembeni au `dialog_close`.
- Seva ndiyo inayomiliki `open`. Ikibadilisha, dirisha hufunguka au hufungwa bila tukio lolote kurudi kwa seva.
- `MojaUI.JS.open("#edit-profile")` na `MojaUI.JS.close("#edit-profile")` hulifungua na kulifunga kutoka `phx-click` yoyote, kwenye kivinjari tu: kama mabadiliko ya seva, hayatumi `on_open_change`. Yatumie kwa dirisha ambalo seva haifuatilii `open` yake.
- Mtumiaji akilifungua au kulifunga (kitufe cha kufungua, Escape, kubofya nje, kitufe cha kufunga), `on_open_change` inapokea `%{"id" => "edit-profile", "open" => false}`, ili hali ya seva ifuate. Bila `on_open_change` seva haiambiwi.

## Sifa

### dialog

- `id`: `id` ya dirisha. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `open`: kama dirisha liko wazi. Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `class`: madarasa ya ziada kwenye kifuniko, ambacho ni `display: contents`.
- `rest`: sifa nyingine kwenye kifuniko.
- `inner_block`: sehemu za dirisha.

### dialog_trigger

- `for`: `id` ya `dialog` ambayo sehemu hii ni yake.
- `variant`: mwonekano wa kitufe, kama kwenye `button`: `default`, `outline`, `secondary`, `ghost`…
- `size`: ukubwa wa kitufe, kama kwenye `button`.
- `label`: jina la kitufe kwa teknolojia saidizi. Linahitajika kitufe kikionyesha aikoni tu.
- `class`: madarasa ya ziada kwenye kitufe.
- `rest`: sifa nyingine kwenye kitufe.
- `inner_block`: maudhui ya kitufe.

### dialog_close

- `for`: `id` ya `dialog` ambayo sehemu hii ni yake.
- `id`: kwa kawaida ni `"<for>-close"`. Kila `dialog_close` nyingine ndani ya dirisha moja ipewe `id` yake.
- `class`: madarasa ya ziada kwenye sehemu.
- `rest`: sifa nyingine kwenye sehemu.
- `inner_block`: kitufe kimoja (`<.button>` au `<button>`), kinachofunga dirisha.

### dialog_content

- `for`: `id` ya `dialog` ambayo sehemu hii ni yake.
- `show_close`: huonyesha kitufe cha kufunga pembeni.
- `close_label`: jina la kitufe cha kufunga kwa teknolojia saidizi. Kwa kawaida ni neno "Funga" lililotafsiriwa.
- `class`: madarasa ya ziada. Yanaunganishwa na ya kijenzi, na yako yanashinda (`sm:max-w-md` inachukua nafasi ya `sm:max-w-lg`).
- `rest`: sifa nyingine kwenye maudhui.
- `inner_block`: maudhui ya dirisha.

### dialog_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa na maelezo.

### dialog_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitufe vya mwisho.

### dialog_title

- `for`: `id` ya `dialog` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa cha dirisha.

### dialog_description

- `for`: `id` ya `dialog` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: maelezo ya dirisha.

## Kibodi

Mtindo: Dialog (Modal)

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamishia kitovu kwenye kipengele kinachofuata ndani ya dirisha; kutoka cha mwisho, hurudi cha kwanza |
| `Shift + Tab` | Huhamishia kitovu kwenye kipengele kilichotangulia ndani ya dirisha; kutoka cha kwanza, huenda cha mwisho |
| `Escape` | Hufunga dirisha na kurudisha kitovu kwenye kitufe cha kufungua |
