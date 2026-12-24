## Usage

```heex
<.context_menu id="file-menu">
  <.context_menu_trigger>Bofya kulia hapa</.context_menu_trigger>
  <.context_menu_content>
    <.context_menu_item>Fungua</.context_menu_item>
  </.context_menu_content>
</.context_menu>
```

## Composition

```text
context_menu
├─ context_menu_trigger
└─ context_menu_content
   ├─ context_menu_item | _checkbox_item | _radio_group
   ├─ context_menu_sub
   ├─ context_menu_label
   └─ context_menu_separator
```

## Ufikikaji

Menyu hii imefichwa hadi iitwe, kwa hiyo toa vitendo hivyo mahali pengine pia.

## Context menu au dropdown menu

`dropdown_menu` ina kitufe kinachoonekana. `context_menu` ni njia ya mkato kwenye kitu.
