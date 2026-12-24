## Usage

```heex
<.dropdown_menu id="actions">
  <.dropdown_menu_trigger>
    <.button variant="outline">Actions</.button>
  </.dropdown_menu_trigger>
  <.dropdown_menu_content>
    <.dropdown_menu_item on_select="archive">Archive</.dropdown_menu_item>
  </.dropdown_menu_content>
</.dropdown_menu>
```

Checkbox, radio and submenu parts are in `dropdown_menu_extras`.

## Composition

```text
dropdown_menu
├─ dropdown_menu_trigger
└─ dropdown_menu_content
   ├─ dropdown_menu_group
   │  ├─ dropdown_menu_label
   │  └─ dropdown_menu_item
   │     └─ dropdown_menu_shortcut
   └─ dropdown_menu_separator
```

## Accessibility

`Enter` opens on the first item, the arrows move and `Escape` returns to the button.

## Dropdown menu or select

A menu runs actions. A `select` holds a value for a form.
