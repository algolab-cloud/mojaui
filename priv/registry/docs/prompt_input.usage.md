## Usage

```heex
<.prompt_input id="ask" on_submit="ask" on_stop="stop" busy={@answering}>
  <:tools>
    <.input_group_button aria-label="Add a file" size="icon-sm">
      <.icon name="paperclip" />
    </.input_group_button>
  </:tools>
</.prompt_input>
```

```elixir
def handle_event("ask", %{"prompt" => text}, socket) do
  # Start the answer, then come back at once.
  {:noreply, assign(socket, answering: true)}
end
```

Leave `busy` off again when the answer is ready. Check the length of the text on the server: the field itself has no limit.

## Composition

```text
prompt_input
├── header (files, a note)
├── the text
└── tools and the button
```

## Accessibility

The field and the button have names in the language of the page. When the send button becomes a stop button it is still the same button, so the focus stays on it. What comes and goes just before the field, such as suggestions, should be hidden and not removed: otherwise the browser moves the field, and the focus is lost. Say in a `role="status"` of your own when the answer is ready.
