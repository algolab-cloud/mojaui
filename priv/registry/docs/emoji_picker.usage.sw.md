## Matumizi

Emoji na majina yake yako kwenye faili lake. Liingize katika `assets/js/app.js`; kwa `--splitting` ya esbuild linapakuliwa kichaguzi cha kwanza kinapoonekana tu:

```js
import "moja_ui/emoji"
```

```heex
<.emoji_picker id="mood" on_select="mood" />
```

```elixir
def handle_event("mood", %{"emoji" => emoji}, socket) do
  {:noreply, assign(socket, :mood, emoji)}
end
```

## Kwenye sehemu ya maandishi

`emoji_button` inafungua kichaguzi katika popover. Kwa `into` emoji inawekwa mahali kasa ilipo:

```heex
<.textarea id="message" name="message" value={@message} />
<.emoji_button id="message-emoji" into="#message" keep_open />
```

## Mitikio

```heex
<.emoji_reactions id={"reactions-#{message.id}"} reactions={message.reactions} on_toggle="react" />
```

```elixir
# message.reactions: [%{emoji: "👍", count: 4, mine: true}]
def handle_event("react", %{"id" => "reactions-" <> id, "emoji" => emoji}, socket) do
  Chat.toggle_reaction(id, socket.assigns.current_user, emoji)
  {:noreply, socket}
end
```
