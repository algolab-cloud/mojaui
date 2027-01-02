defmodule MojaUI.Examples.EmojiPicker.Message do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.EmojiPicker
  import MojaUI.Components.Icon
  import MojaUI.Components.Textarea

  def title, do: dgettext("examples", "In a message")

  def description,
    do:
      dgettext(
        "examples",
        "`into` puts the emoji in the text, where the cursor is. The server hears it as if it was typed."
      )

  def mount(socket), do: {:ok, assign(socket, text: "", sent: [])}

  def handle_event("write", %{"text" => text}, socket),
    do: {:noreply, assign(socket, :text, text)}

  def handle_event("send", %{"text" => text}, socket) do
    case String.trim(text) do
      "" ->
        {:noreply, socket}

      text ->
        {:noreply, assign(socket, text: "", sent: Enum.take([text | socket.assigns.sent], 3))}
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-3">
      <p
        :for={text <- Enum.reverse(@sent)}
        class="max-w-[80%] justify-self-end rounded-lg bg-primary px-3 py-2 text-sm break-words text-primary-foreground"
      >
        {text}
      </p>
      <form
        id={"#{@id}-form"}
        phx-change="write"
        phx-submit="send"
        phx-target={@myself}
        class="grid gap-2 rounded-lg border p-2"
      >
        <.textarea
          id={"#{@id}-text"}
          name="text"
          value={@text}
          rows="2"
          aria-label={dgettext("examples", "Message")}
          placeholder={dgettext("examples", "Write a message")}
        />
        <div class="flex justify-between">
          <.emoji_button id={"#{@id}-emoji"} into={"##{@id}-text"} keep_open />
          <.button type="submit" size="icon" label={dgettext("examples", "Send")}>
            <.icon name="send" />
          </.button>
        </div>
      </form>
    </div>
    """
  end
end
