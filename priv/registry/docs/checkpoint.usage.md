## Usage

```heex
<.marker variant="separator">
  <.marker_content class="flex items-center gap-2">
    Price list in order
    <.button variant="outline" size="xs" phx-click="restore" phx-value-id="42">Restore</.button>
  </.marker_content>
</.marker>
```

Name the point by what was reached, not by its number or its time.

Keep what was dropped until the next message is sent, so that a wrong press can be undone.

## Composition

```text
marker
└── marker_content
    └── button
```

## Accessibility

Turns that disappear are not noticed by everyone. Say in a `role="status"` that the conversation went back.
