## Usage

```heex
<.popover id="context">
  <.popover_trigger for="context" size="sm">24% of the context</.popover_trigger>
  <.popover_content for="context" class="grid w-64 gap-3">
    <.popover_title for="context">Context</.popover_title>
    <.progress value={24} label="Context used" />
  </.popover_content>
</.popover>
```

Take the numbers from the answer of your model, not from a guess of your own. Show the price only when you know it.

## Composition

```text
popover
├── popover_trigger
└── popover_content
    ├── popover_header
    └── progress
```

## Accessibility

It opens by a press, so it works with a finger and with a keyboard. The percentage is in words on the button and not only in a drawing.
