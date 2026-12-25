## Usage

```heex
<.collapsible :let={trigger} id="thought" open={@open} on_open_change="open">
  <.collapsible_trigger {trigger}>
    <.marker_content shimmer={@thinking}>
      {if @thinking, do: "Thinking…", else: "Thought for 4 seconds"}
    </.marker_content>
  </.collapsible_trigger>
  <.collapsible_content class="space-y-3 text-muted-foreground">
    <p :for={{text, i} <- Enum.with_index(@thoughts)} :key={i}>{text}</p>
  </.collapsible_content>
</.collapsible>
```

The server holds `open`: true when the thinking begins, false when the answer begins. A person who opens or closes it is heard by `on_open_change`, and from then on it is theirs.

In an old conversation a folded `trace_step` is enough.

## Composition

```text
collapsible
├── collapsible_trigger
└── collapsible_content
```

## Accessibility

The thoughts are not spoken as they come. Whoever wants them opens the button and reads.
