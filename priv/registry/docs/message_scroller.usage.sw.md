## Matumizi

`message_scroller/1` ni eneo la kusogeza la mazungumzo. Liweke ndani ya kisanduku chenye urefu.

```heex
<div class="h-96">
  <.message_scroller id="chat">
    <.message_scroller_viewport>
      <.message_scroller_content id="chat-list">
        <.message_scroller_item id="m1">Habari</.message_scroller_item>
      </.message_scroller_content>
    </.message_scroller_viewport>
    <.message_scroller_button />
  </.message_scroller>
</div>
```

## Muundo

```text
message_scroller
├── message_scroller_viewport
│   └── message_scroller_content
│       └── message_scroller_item
└── message_scroller_button
```

## Streams

Weka `phx-update="stream"` kwenye `message_scroller_content/1` na utumie id ya DOM ya stream kwenye kila kipengee, ili ujumbe mpya na wa zamani ufike bila kutuma tena orodha yote.

## Swali jipya juu

Kwenye mazungumzo na msaidizi, weka `anchor_turns` kwenye `message_scroller/1` na `scroll_anchor` kwenye ujumbe wa mtu mwenyewe. Swali jipya huenda juu, sehemu ndogo ya jibu lililopita ikibaki juu yake, na jibu lake linasomwa tangu mwanzo.
