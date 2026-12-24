## Usage

```heex
<.alert_dialog id="delete">
  <.alert_dialog_trigger for="delete" variant="destructive">Futa</.alert_dialog_trigger>
  <.alert_dialog_content for="delete">
    <.alert_dialog_header>
      <.alert_dialog_title for="delete">Ufute faili hili?</.alert_dialog_title>
      <.alert_dialog_description for="delete">Hili haliwezi kutenduliwa.</.alert_dialog_description>
    </.alert_dialog_header>
    <.alert_dialog_footer>
      <.alert_dialog_cancel for="delete"><.button variant="outline">Ghairi</.button></.alert_dialog_cancel>
      <.alert_dialog_action for="delete"><.button variant="destructive">Futa</.button></.alert_dialog_action>
    </.alert_dialog_footer>
  </.alert_dialog_content>
</.alert_dialog>
```

## Composition

```text
alert_dialog
├─ alert_dialog_trigger
└─ alert_dialog_content
   ├─ alert_dialog_header
   │  ├─ alert_dialog_title
   │  └─ alert_dialog_description
   └─ alert_dialog_footer
      ├─ alert_dialog_cancel
      └─ alert_dialog_action
```

## Ufikikaji

Kitovu kinaanzia kwenye Ghairi, kwa hiyo kubonyeza `Enter` kwa mazoea hakuleti madhara. Taja kitu kinachobadilishwa kwenye kichwa.

## Alert dialog au dialog

Alert dialog huuliza swali moja na haiwezi kufungwa kwa kubofya nje. Kwa fomu na chochote mtu anaweza kuachana nacho, tumia `dialog`.
