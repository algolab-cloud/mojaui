## Usage

```heex
<.message_scroller id="chat" class="h-96">
  <.message_scroller_viewport aria-label="Conversation">
    <.message_scroller_content announce={false}>
      <.message_scroller_item :for={turn <- @turns} :key={turn.id} id={"turn-#{turn.id}"}>
        <.message align={if turn.role == "user", do: "end", else: "start"}>
          <.message_content>
            <.bubble variant={if turn.role == "user", do: "muted", else: "ghost"}>
              <.bubble_content class="space-y-3">
                <p :for={{text, i} <- Enum.with_index(turn.paragraphs)} :key={i}>{text}</p>
              </.bubble_content>
            </.bubble>
          </.message_content>
        </.message>
      </.message_scroller_item>
    </.message_scroller_content>
  </.message_scroller_viewport>
  <.message_scroller_button />
</.message_scroller>
<p role="status" class="sr-only">{@said}</p>
<.prompt_input id="ask" on_submit="ask" on_stop="stop" busy={@busy} />
```

Split an answer into paragraphs and give each one a `:key`. A new word then sends the last paragraph and not the whole conversation.

Let a process of its own write the answer, not the page. Then a reload or a lost connection does not end it. The guide [AI chat](/docs/ai-chat) shows how, and [the example page](/examples/chat) does it.

## Composition

```text
message_scroller
├── message_scroller_viewport
│   └── message_scroller_content
│       └── message_scroller_item (one for each turn)
│           └── message
│               └── bubble
└── message_scroller_button
prompt_input
```

## Accessibility

`announce={false}` keeps a screen reader from speaking every word as it comes. Say what matters in a `role="status"`: that the assistant is answering, and that the answer is ready.
