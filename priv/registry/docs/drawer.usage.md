## Usage

```heex
<.drawer id="goal">
  <.drawer_trigger for="goal" variant="outline">Set a target</.drawer_trigger>
  <.drawer_content for="goal">
    <.drawer_header>
      <.drawer_title for="goal">Daily target</.drawer_title>
      <.drawer_description for="goal">How many calls a day?</.drawer_description>
    </.drawer_header>
  </.drawer_content>
</.drawer>
```

## Composition

```text
drawer
├─ drawer_trigger
└─ drawer_content
   ├─ drawer_header
   │  ├─ drawer_title
   │  └─ drawer_description
   └─ drawer_footer
      └─ drawer_close
```

## Accessibility

Dragging is never the only way to close: Escape and a `drawer_close` work too.

## Drawer or dialog

A drawer suits a phone and a thumb. A dialog suits a wide screen.
