## Usage

Wrap the page in `sidebar_provider/1`, then place the sidebar beside `sidebar_inset/1`.

```heex
<.sidebar_provider>
  <.sidebar id="main-sidebar">
    <.sidebar_content>
      <.sidebar_menu>
        <.sidebar_menu_item>
          <.sidebar_menu_button href="/orders">Orders</.sidebar_menu_button>
        </.sidebar_menu_item>
      </.sidebar_menu>
    </.sidebar_content>
  </.sidebar>
  <.sidebar_inset>
    <.sidebar_trigger for="main-sidebar" />
  </.sidebar_inset>
</.sidebar_provider>
```

## Composition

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

## State and keys

The server owns `open`; `on_open_change` tells it when the person changes it. `Ctrl` or `⌘` with `B` toggles the sidebar; set `shortcut` to another letter or `false`.
