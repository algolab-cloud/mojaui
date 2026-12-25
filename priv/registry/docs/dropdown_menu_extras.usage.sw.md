## Usage

```heex
<.dropdown_menu id="view">
  <.dropdown_menu_trigger><.button>Mwonekano</.button></.dropdown_menu_trigger>
  <.dropdown_menu_content>
    <.dropdown_menu_checkbox_item value="status" checked={@status} on_change="toggle">Upau wa hali</.dropdown_menu_checkbox_item>
  </.dropdown_menu_content>
</.dropdown_menu>
```

Sehemu hizi huwekwa ndani ya `dropdown_menu_content`.

## Composition

```text
dropdown_menu_content
├─ dropdown_menu_checkbox_item
├─ dropdown_menu_radio_group
│  └─ dropdown_menu_radio_item
└─ dropdown_menu_sub
   ├─ dropdown_menu_sub_trigger
   └─ dropdown_menu_sub_content
```

## Ufikikaji

Vipengee vinatangaza kama vimewekwa alama.
