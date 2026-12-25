## Usage

The list and each panel take `for` with the tabs' id. Mark the first open panel `selected`.

```heex
<.tabs id="settings" value="account">
  <.tabs_list for="settings" label="Settings">
    <.tabs_trigger for="settings" value="account">Account</.tabs_trigger>
  </.tabs_list>
  <.tabs_content for="settings" value="account" selected>Your account.</.tabs_content>
</.tabs>
```

## Composition

```text
tabs
├── tabs_list
│   └── tabs_trigger
└── tabs_content
```

## Tabs or navigation

Use `nav_tabs/1` when each tab is its own page with an address.
