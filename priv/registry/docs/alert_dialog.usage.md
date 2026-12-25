## Usage

```heex
<.alert_dialog id="delete">
  <.alert_dialog_trigger for="delete" variant="destructive">Delete</.alert_dialog_trigger>
  <.alert_dialog_content for="delete">
    <.alert_dialog_header>
      <.alert_dialog_title for="delete">Delete this file?</.alert_dialog_title>
      <.alert_dialog_description for="delete">This cannot be undone.</.alert_dialog_description>
    </.alert_dialog_header>
    <.alert_dialog_footer>
      <.alert_dialog_cancel for="delete"><.button variant="outline">Cancel</.button></.alert_dialog_cancel>
      <.alert_dialog_action for="delete"><.button variant="destructive">Delete</.button></.alert_dialog_action>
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

## Accessibility

Focus opens on Cancel, so pressing `Enter` by habit does no harm. Name the thing being changed in the title.

## Alert dialog or dialog

An alert dialog asks one question and cannot be dismissed by clicking outside. For forms and anything the person may leave, use `dialog`.
