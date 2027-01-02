## Usage

The emoji and their names are a file of their own. Import it in `assets/js/app.js`; with esbuild's `--splitting` it is downloaded only when the first picker shows:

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

## In a text field

`emoji_button` opens the picker in a popover. With `into` the emoji goes where the cursor is:

```heex
<.textarea id="message" name="message" value={@message} />
<.emoji_button id="message-emoji" into="#message" keep_open />
```

## Reactions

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
