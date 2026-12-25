## Usage

```heex
<.marker variant="separator">
  <.marker_content>Today</.marker_content>
</.marker>
```

While something is being worked on, let the text shine, and swap it when the work is done:

```heex
<.marker role="status">
  <.marker_content shimmer={@working}>
    {if @working, do: "Reading 12 invoices…", else: "12 invoices read"}
  </.marker_content>
</.marker>
```

## Composition

```text
marker
├── marker_icon
└── marker_content
```

## Accessibility

A line that changes by itself needs `role="status"`, so a screen reader hears the new text. The icon is hidden from it and the shine says nothing, so write what happens in words. The shine stops when the reader asks for less motion.
