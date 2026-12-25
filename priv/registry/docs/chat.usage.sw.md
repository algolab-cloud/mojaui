## Matumizi

```heex
<.message_scroller id="chat" class="h-96">
  <.message_scroller_viewport aria-label="Mazungumzo">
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

Gawanya jibu katika aya na upe kila moja `:key`. Hapo neno jipya hutuma aya ya mwisho tu, si mazungumzo yote.

Acha mchakato wake wenyewe uandike jibu, si ukurasa. Hapo kupakia upya au kupoteza muunganisho hakulikatishi. Mwongozo [Mazungumzo ya AI](/docs/ai-chat) unaonyesha jinsi, na [ukurasa wa mfano](/examples/chat) unafanya hivyo.

## Muundo

```text
message_scroller
├── message_scroller_viewport
│   └── message_scroller_content
│       └── message_scroller_item (moja kwa kila zamu)
│           └── message
│               └── bubble
└── message_scroller_button
prompt_input
```

## Ufikikaji

`announce={false}` huzuia kisoma skrini kutamka kila neno linapokuja. Sema yaliyo muhimu katika `role="status"`: kwamba msaidizi anajibu, na kwamba jibu liko tayari.
