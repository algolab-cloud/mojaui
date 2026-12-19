Swali juu ya ukurasa linalopaswa kujibiwa kabla mtumiaji hajaendelea.

Daraja C: dirisha la tahadhari la UI SDK (`import "moja_ui/alert_dialog"`). Mkakati: attrs, kama `dialog` (`docs/decisions/M0-01-container-strategy.md`). Tofauti na dirisha la kawaida, lina jukumu `alertdialog`, kubofya nje hakulifungi kamwe, na linafunguka kitovu kikiwa kwenye kitufe cha kughairi, jibu lisilo na madhara.

```heex
<.alert_dialog id="delete-account" open={@confirming} on_open_change="confirming">
  <.alert_dialog_trigger for="delete-account" variant="destructive">
    Futa akaunti
  </.alert_dialog_trigger>
  <.alert_dialog_content for="delete-account">
    <.alert_dialog_header>
      <.alert_dialog_title for="delete-account">Ufute akaunti yako?</.alert_dialog_title>
      <.alert_dialog_description for="delete-account">
        Hili haliwezi kutenduliwa.
      </.alert_dialog_description>
    </.alert_dialog_header>
    <.alert_dialog_footer>
      <.alert_dialog_cancel for="delete-account">
        <.button variant="outline">Ghairi</.button>
      </.alert_dialog_cancel>
      <.alert_dialog_action for="delete-account">
        <.button variant="destructive" phx-click="delete">Futa</.button>
      </.alert_dialog_action>
    </.alert_dialog_footer>
  </.alert_dialog_content>
</.alert_dialog>
```

Kila sehemu inapokea `for`, yaani `id` ya `alert_dialog` yake, na kutengeneza `id` yake kutoka kwake (`delete-account-content`, `delete-account-title`…), kwa sababu UI SDK inahitaji `id` thabiti kutoka kwa seva kwenye kila sehemu.

`alert_dialog_cancel` na `alert_dialog_action` zinafunika kitufe chako, kama `asChild` ya shadcn. Zote mbili hufunga dirisha. Kitufe cha kitendo kinabaki na `phx-click` yake, kwa hiyo kitendo ni tukio la kawaida la LiveView; kufungwa kunakofuata kunafika kwa `on_open_change` kama `open: false`. Kitovu huanzia kwenye kitufe cha kughairi popote kilipo chini ya dirisha.

`alert_dialog_title` inahitajika ndani ya `alert_dialog_content`: UI SDK inaelekeza `aria-labelledby` ya maudhui kwake. `alert_dialog_description` inakuwa `aria-describedby`; iweke, kwa sababu swali linahitaji matokeo yake.

## Kufungua na kufunga

- Mtumiaji hulifungua kwa kitufe cha kufungua, na hulifunga kwa Escape, kitufe cha kughairi au kitufe cha kitendo. Kubofya nje hakufanyi chochote.
- Seva ndiyo inayomiliki `open`. Ikibadilisha, dirisha hufunguka au hufungwa bila tukio lolote kurudi. `MojaUI.JS.open("#delete-account")` na `MojaUI.JS.close("#delete-account")` hufanya hivyo hivyo kwenye kivinjari tu.
- Mtumiaji akilifungua au kulifunga, `on_open_change` inapokea `%{"id" => "delete-account", "open" => false}`.

## Sifa

### alert_dialog

- `id`: `id` ya dirisha. Kila sehemu inaipokea kama `for` na kutengeneza `id` yake kutoka kwake.
- `open`: kama dirisha liko wazi. Seva ndiyo inayoimiliki; ikibadilisha, hakuna tukio linalorudi.
- `on_open_change`: jina la tukio au `%JS{}`, linalotumwa mtumiaji akifungua au kufunga: `%{"id" => id, "open" => boolean}`.
- `target`: `phx-target` ya `on_open_change`.
- `class`: madarasa ya ziada kwenye kifuniko, ambacho ni `display: contents`.
- `rest`: sifa nyingine kwenye kifuniko.
- `inner_block`: sehemu za dirisha.

### alert_dialog_trigger

- `for`: `id` ya `alert_dialog` ambayo sehemu hii ni yake.
- `variant`: mwonekano wa kitufe, kama kwenye `button`: `default`, `destructive`, `outline`…
- `size`: ukubwa wa kitufe, kama kwenye `button`.
- `label`: jina la kitufe kwa teknolojia saidizi. Linahitajika kitufe kikionyesha aikoni tu.
- `class`: madarasa ya ziada kwenye kitufe.
- `rest`: sifa nyingine kwenye kitufe.
- `inner_block`: maudhui ya kitufe.

### alert_dialog_content

- `for`: `id` ya `alert_dialog` ambayo sehemu hii ni yake.
- `size`: `sm` ni dirisha jembamba ambalo vitufe vyake viwili vinagawana upana wa sehemu ya chini.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine kwenye maudhui.
- `inner_block`: maudhui ya dirisha.

### alert_dialog_cancel

- `for`: `id` ya `alert_dialog` ambayo sehemu hii ni yake.
- `id`: kwa kawaida ni `"<for>-cancel"`. Kitovu huanzia kwenye kitufe kilicho ndani yake.
- `class`: madarasa ya ziada kwenye sehemu.
- `rest`: sifa nyingine kwenye sehemu.
- `inner_block`: kitufe kimoja (`<.button variant="outline">` au `<button>`), kinachofunga dirisha.

### alert_dialog_action

- `for`: `id` ya `alert_dialog` ambayo sehemu hii ni yake.
- `id`: kwa kawaida ni `"<for>-action"`. Kila kitendo kingine ndani ya dirisha moja kipewe `id` yake.
- `class`: madarasa ya ziada kwenye sehemu.
- `rest`: sifa nyingine kwenye sehemu.
- `inner_block`: kitufe kimoja, kinachofunga dirisha. `phx-click` yake (au `type="submit"` yenye `form`) ndiyo hufanya kazi.

### alert_dialog_header

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kichwa na maelezo.

### alert_dialog_footer

- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: vitufe vya majibu.

### alert_dialog_title

- `for`: `id` ya `alert_dialog` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: swali.

### alert_dialog_description

- `for`: `id` ya `alert_dialog` ambayo sehemu hii ni yake.
- `class`: madarasa ya ziada.
- `rest`: sifa nyingine.
- `inner_block`: kinachotokea mtumiaji akikubali.

## Kibodi

Mtindo: Alert Dialog

| Kitufe | Kitendo |
| --- | --- |
| `Tab` | Huhamishia kitovu kwenye kipengele kinachofuata ndani ya dirisha; kutoka cha mwisho, hurudi cha kwanza |
| `Shift + Tab` | Huhamishia kitovu kwenye kipengele kilichotangulia ndani ya dirisha; kutoka cha kwanza, huenda cha mwisho |
| `Escape` | Hufunga dirisha na kurudisha kitovu kwenye kitufe cha kufungua |
