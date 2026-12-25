## Usage

A `message/1` is one turn in a conversation. `align="end"` puts it on your own side. The words usually sit in a `bubble/1`.

```heex
<.message align="end">
  <.message_content>
    <.bubble><.bubble_content>Your order is ready.</.bubble_content></.bubble>
    <.message_footer>Delivered</.message_footer>
  </.message_content>
</.message>
```

## Composition

```text
message_group
└── message
    ├── message_avatar
    └── message_content
        ├── message_header
        ├── bubble or attachment
        └── message_footer
```

## Accessibility

Give icon-only actions a `label`. Say delivery states in words, not in colour alone.
