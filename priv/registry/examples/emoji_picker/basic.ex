defmodule MojaUI.Examples.EmojiPicker.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EmojiPicker

  def title, do: dgettext("examples", "All emoji")

  def description,
    do:
      dgettext(
        "examples",
        "Search, look through the groups, or choose a skin tone. Those used last come first."
      )

  def mount(socket), do: {:ok, assign(socket, :chosen, nil)}

  def handle_event("chosen", %{"emoji" => emoji, "name" => name}, socket),
    do: {:noreply, assign(socket, :chosen, {emoji, name})}

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col items-center gap-4">
      <.emoji_picker id={"#{@id}-picker"} on_select="chosen" target={@myself} />
      <p class="h-5 text-sm text-muted-foreground">
        <span :if={@chosen}>{elem(@chosen, 0)} {elem(@chosen, 1)}</span>
      </p>
    </div>
    """
  end
end
