## Matumizi

Lipe kundi na kila paneli `id`. Ukubwa ni asilimia.

```heex
<.resizable_panel_group id="split" class="h-64 rounded-lg border">
  <.resizable_panel id="split-list" default_size={30}>Orodha</.resizable_panel>
  <.resizable_handle with_handle />
  <.resizable_panel id="split-detail" default_size={70}>Maelezo</.resizable_panel>
</.resizable_panel_group>
```

## Muundo

```text
resizable_panel_group
├── resizable_panel
├── resizable_handle
└── resizable_panel
```
