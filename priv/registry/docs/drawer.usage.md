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

## Resting heights

```heex
<.drawer id="places" snap_points={[0.4, 0.7, 1]} on_snap_change="height">
  <.drawer_trigger for="places">Show places</.drawer_trigger>
  <.drawer_content for="places" size="full" handle="button">…</.drawer_content>
</.drawer>
```

## Accessibility

Dragging is never the only way: Escape and a `drawer_close` close it too, and with `handle="button"` the resting height is changed by a press or the arrow keys.

## Drawer or dialog

A drawer suits a phone and a thumb. A dialog suits a wide screen. `desktop="dialog"` gives you both from one piece of markup, and keeps what was typed when the window changes its width.
