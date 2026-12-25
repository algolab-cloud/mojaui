## Matumizi

```heex
<.popover id="context">
  <.popover_trigger for="context" size="sm">24% ya muktadha</.popover_trigger>
  <.popover_content for="context" class="grid w-64 gap-3">
    <.popover_title for="context">Muktadha</.popover_title>
    <.progress value={24} label="Muktadha uliotumika" />
  </.popover_content>
</.popover>
```

Chukua namba kutoka kwenye jibu la modeli yako, usizikisie. Onyesha gharama ukiwa unaijua tu.

## Muundo

```text
popover
├── popover_trigger
└── popover_content
    ├── popover_header
    └── progress
```

## Ufikikaji

Hufunguka kwa kubonyeza, kwa hiyo hufanya kazi kwa kidole na kwa kibodi. Asilimia imeandikwa kwenye kitufe, si mchoro tu.
