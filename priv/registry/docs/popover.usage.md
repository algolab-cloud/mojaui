## Usage

Every part takes `for` with the popover's id.

```heex
<.popover id="filters">
  <.popover_trigger for="filters">Filters</.popover_trigger>
  <.popover_content for="filters">
    <.popover_header>
      <.popover_title for="filters">Filters</.popover_title>
      <.popover_description for="filters">Narrow the list.</.popover_description>
    </.popover_header>
  </.popover_content>
</.popover>
```

## Composition

```text
popover
├── popover_trigger or popover_anchor
└── popover_content
    ├── popover_header: popover_title, popover_description
    └── popover_close
```

## Popover or dialog

A popover leaves the page usable and closes on a press outside. Use `dialog/1` when the person must decide before going on.
