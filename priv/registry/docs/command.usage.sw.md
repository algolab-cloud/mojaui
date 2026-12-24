## Usage

```heex
<.command id="palette">
  <.command_input for="palette" />
  <.command_empty for="palette" />
  <.command_list for="palette">
    <.command_group for="palette" key="pages" heading="Kurasa">
      <.command_item for="palette" value="home">Mwanzo</.command_item>
    </.command_group>
  </.command_list>
</.command>
```

`on_select` inapokea thamani ya kipengee kilichochaguliwa.

## Composition

```text
command | command_dialog
├─ command_input
├─ command_empty
└─ command_list
   ├─ command_group
   │  └─ command_item
   └─ command_separator
```

Kila sehemu inachukua `for`, kitambulisho cha `command`.

## Ufikikaji

Kitovu kinabaki kwenye sehemu ya kutafuta huku mishale ikisogeza mwangaza.
