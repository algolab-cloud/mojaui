## Usage

```heex
<.menubar id="app-bar" label="Application">
  <.menubar_menu>
    <.menubar_trigger id="app-bar-file">File</.menubar_trigger>
    <.menubar_content>
      <.menubar_item on_select="save">Save</.menubar_item>
    </.menubar_content>
  </.menubar_menu>
</.menubar>
```

## Composition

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

## Menubar or dropdown menu

A menubar is for an app with several menus always in view. For one button with one menu use `dropdown_menu/1`.
