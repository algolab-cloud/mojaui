## Matumizi

Orodha na kila paneli zinapokea `for` yenye id ya tabs. Weka `selected` kwenye paneli ya kwanza iliyo wazi.

```heex
<.tabs id="settings" value="account">
  <.tabs_list for="settings" label="Mipangilio">
    <.tabs_trigger for="settings" value="account">Akaunti</.tabs_trigger>
  </.tabs_list>
  <.tabs_content for="settings" value="account" selected>Akaunti yako.</.tabs_content>
</.tabs>
```

## Muundo

```text
tabs
├── tabs_list
│   └── tabs_trigger
└── tabs_content
```

## Tabs au urambazaji

Tumia `nav_tabs/1` kila kichupo kinapokuwa ukurasa wake wenye anwani.
