## Usage

Give the group and each panel an `id`. Sizes are percentages.

```heex
<.resizable_panel_group id="split" class="h-64 rounded-lg border">
  <.resizable_panel id="split-list" default_size={30}>List</.resizable_panel>
  <.resizable_handle with_handle />
  <.resizable_panel id="split-detail" default_size={70}>Detail</.resizable_panel>
</.resizable_panel_group>
```

## Composition

```text
resizable_panel_group
├── resizable_panel
├── resizable_handle
└── resizable_panel
```
