## Matumizi

```heex
<.menubar id="app-bar" label="Programu">
  <.menubar_menu>
    <.menubar_trigger id="app-bar-file">Faili</.menubar_trigger>
    <.menubar_content>
      <.menubar_item on_select="save">Hifadhi</.menubar_item>
    </.menubar_content>
  </.menubar_menu>
</.menubar>
```

## Muundo

```text
menubar
└── menubar_menu
    ├── menubar_trigger
    └── menubar_content
        ├── menubar_label / menubar_separator
        ├── menubar_item (menubar_shortcut)
        ├── menubar_checkbox_item
        ├── menubar_radio_group
        │   └── menubar_radio_item
        └── menubar_sub
            ├── menubar_sub_trigger
            └── menubar_sub_content
```

## Menubar au dropdown menu

Menubar ni kwa programu yenye menyu kadhaa zinazoonekana kila wakati. Kwa kitufe kimoja chenye menyu moja tumia `dropdown_menu/1`.
