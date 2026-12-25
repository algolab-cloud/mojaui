## Usage

```heex
<ul aria-label="Suggestions" class="flex gap-2 overflow-x-auto">
  <li :for={text <- @suggestions} class="shrink-0">
    <.button variant="outline" size="sm" phx-click="ask" phx-value-prompt={text}>{text}</.button>
  </li>
</ul>
<.prompt_input id="ask" on_submit="ask" />
```

With `phx-value-prompt` a suggestion sends the same event as the field, so one `handle_event` serves both. To put the text in the field instead, set the `value` of `prompt_input`.

## Composition

```text
list
└── button
prompt_input
```

## Accessibility

They are in a list with a name, so a screen reader says how many there are.
