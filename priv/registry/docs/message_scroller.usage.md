## Usage

`message_scroller/1` is the scrolling area of a chat. Put it in a box with a height.

```heex
<div class="h-96">
  <.message_scroller id="chat">
    <.message_scroller_viewport>
      <.message_scroller_content id="chat-list">
        <.message_scroller_item id="m1">Hello</.message_scroller_item>
      </.message_scroller_content>
    </.message_scroller_viewport>
    <.message_scroller_button />
  </.message_scroller>
</div>
```

## Composition

```text
message_scroller
├── message_scroller_viewport
│   └── message_scroller_content
│       └── message_scroller_item
└── message_scroller_button
```

## Streams

Put `phx-update="stream"` on `message_scroller_content/1` and use the stream's DOM id on each item, so new and older messages arrive without re-sending the list.
