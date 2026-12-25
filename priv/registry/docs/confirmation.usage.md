## Usage

```heex
<.item variant="outline" size="sm" role="group" aria-labelledby="ask-title">
  <.item_content>
    <.item_title id="ask-title">Send 14 reminders by e-mail?</.item_title>
    <.item_description>To customers with an old invoice.</.item_description>
  </.item_content>
  <.item_actions>
    <.button variant="outline" size="sm" phx-click="answer" phx-value-answer="no">Refuse</.button>
    <.button size="sm" phx-click="answer" phx-value-answer="yes">Allow</.button>
  </.item_actions>
</.item>
```

Ask on the server and wait there: the assistant must not go on until the answer has arrived. Check who answers, as with any other event.

After the answer, show a `trace_step` in the same place. Use the status `skipped` for what was refused.

## Composition

```text
item
├── item_media
├── item_content
│   ├── item_title
│   └── item_description
└── item_actions
    └── button
trace_step (after the answer)
```

## Accessibility

The question names the group, so the buttons are read with it. When the buttons disappear, move the focus to the result, as the example does.
