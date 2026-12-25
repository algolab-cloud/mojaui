## Matumizi

```heex
<.navigation_menu id="nav" label="Tovuti">
  <.navigation_menu_list for="nav">
    <.navigation_menu_item for="nav" value="help">
      <.navigation_menu_trigger for="nav" value="help">Msaada</.navigation_menu_trigger>
      <.navigation_menu_content for="nav" value="help">
        <.navigation_menu_link for="nav" href="/help">Maswali</.navigation_menu_link>
      </.navigation_menu_content>
    </.navigation_menu_item>
  </.navigation_menu_list>
</.navigation_menu>
```

## Muundo

```text
navigation_menu
└── navigation_menu_list
    ├── navigation_menu_item
    │   ├── navigation_menu_trigger
    │   └── navigation_menu_content
    │       └── navigation_menu_link
    └── navigation_menu_indicator
```

## Kibodi na viungo

Hivi ni viungo, si vipengee vya menyu: Tab inapita kwavyo kama kwenye ukurasa wowote. Sehemu zinapokea `for` yenye id ya menyu.
