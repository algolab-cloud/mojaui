## Usage

A `marker/1` is a row that says something about the conversation: a status, a date, a step.

```heex
<.marker variant="separator">
  <.marker_content>Today</.marker_content>
</.marker>
```

## Composition

```text
marker
├── marker_icon
└── marker_content
```

## Accessibility

Give a changing status `role="status"` so it is announced. Icons are decoration; put the meaning in the content.
