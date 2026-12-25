## Usage

```heex
<.navigation_menu id="nav" label="Site">
  <.navigation_menu_list for="nav">
    <.navigation_menu_item for="nav" value="help">
      <.navigation_menu_trigger for="nav" value="help">Help</.navigation_menu_trigger>
      <.navigation_menu_content for="nav" value="help">
        <.navigation_menu_link for="nav" href="/help">Questions</.navigation_menu_link>
      </.navigation_menu_content>
    </.navigation_menu_item>
  </.navigation_menu_list>
</.navigation_menu>
```

## Composition

```text
navigation_menu
└── navigation_menu_list
    ├── navigation_menu_item
    │   ├── navigation_menu_trigger
    │   └── navigation_menu_content
    │       └── navigation_menu_link
    └── navigation_menu_indicator
```

## Keyboard and links

These are links, not menu items: Tab moves through them as on any page. Parts take `for` with the menu's id.
