## Matumizi

Zungushia ukurasa `sidebar_provider/1`, kisha weka upau kando ya `sidebar_inset/1`.

```heex
<.sidebar_provider>
  <.sidebar id="main-sidebar">
    <.sidebar_content>
      <.sidebar_menu>
        <.sidebar_menu_item>
          <.sidebar_menu_button href="/orders">Oda</.sidebar_menu_button>
        </.sidebar_menu_item>
      </.sidebar_menu>
    </.sidebar_content>
  </.sidebar>
  <.sidebar_inset>
    <.sidebar_trigger for="main-sidebar" />
  </.sidebar_inset>
</.sidebar_provider>
```

## Muundo

```text
sidebar_provider
├── sidebar
│   ├── sidebar_header (sidebar_input)
│   ├── sidebar_content
│   │   └── sidebar_group
│   │       ├── sidebar_group_label / sidebar_group_action
│   │       └── sidebar_menu
│   │           └── sidebar_menu_item
│   │               ├── sidebar_menu_button
│   │               ├── sidebar_menu_action / sidebar_menu_badge
│   │               └── sidebar_menu_sub
│   ├── sidebar_footer
│   └── sidebar_rail
└── sidebar_inset (sidebar_trigger)
```

## Hali na vitufe

Seva inamiliki `open`; `on_open_change` inaiambia mtu anapoibadilisha. `Ctrl` au `⌘` pamoja na `B` inafungua na kufunga; weka `shortcut` kuwa herufi nyingine au `false`.
