## Usage

```heex
<.dropdown_menu id="actions">
  <.dropdown_menu_trigger>
    <.button variant="outline">Vitendo</.button>
  </.dropdown_menu_trigger>
  <.dropdown_menu_content>
    <.dropdown_menu_item on_select="archive">Hifadhi</.dropdown_menu_item>
  </.dropdown_menu_content>
</.dropdown_menu>
```

Sehemu za visanduku, chaguo moja na menyu ndogo ziko kwenye `dropdown_menu_extras`.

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

## Ufikikaji

`Enter` inafungua kwenye kipengee cha kwanza, mishale inasogea na `Escape` inarudi kwenye kitufe.

## Dropdown menu au select

Menyu inaendesha vitendo. `select` inashikilia thamani ya fomu.
