## Matumizi

Kila sehemu inapokea `for` yenye id ya popover.

```heex
<.popover id="filters">
  <.popover_trigger for="filters">Vichujio</.popover_trigger>
  <.popover_content for="filters">
    <.popover_header>
      <.popover_title for="filters">Vichujio</.popover_title>
      <.popover_description for="filters">Punguza orodha.</.popover_description>
    </.popover_header>
  </.popover_content>
</.popover>
```

## Muundo

```text
popover
├── popover_trigger au popover_anchor
└── popover_content
    ├── popover_header: popover_title, popover_description
    └── popover_close
```

## Popover au dialog

Popover inaacha ukurasa ukitumika na inafungwa ukibonyeza nje. Tumia `dialog/1` mtu anapopaswa kuamua kabla ya kuendelea.
