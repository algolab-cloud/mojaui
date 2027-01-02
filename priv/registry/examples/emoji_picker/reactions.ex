defmodule MojaUI.Examples.EmojiPicker.Reactions do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.EmojiPicker

  @start [
    %{emoji: "👍", count: 4, mine: true},
    %{emoji: "🎉", count: 2, mine: false},
    %{emoji: "❤️", count: 1, mine: false}
  ]

  def title, do: dgettext("examples", "Reactions")

  def description,
    do:
      dgettext(
        "examples",
        "Press one to add yours or to take it back. The button at the end has six quick ones, and all the others."
      )

  def mount(socket), do: {:ok, assign(socket, :reactions, @start)}

  def handle_event("react", %{"emoji" => emoji}, socket) do
    {:noreply, update(socket, :reactions, &toggle(&1, emoji))}
  end

  defp toggle(reactions, emoji) do
    case Enum.find(reactions, &(&1.emoji == emoji)) do
      nil ->
        reactions ++ [%{emoji: emoji, count: 1, mine: true}]

      %{mine: true, count: 1} ->
        Enum.reject(reactions, &(&1.emoji == emoji))

      %{mine: mine} ->
        by = if mine, do: -1, else: 1

        Enum.map(
          reactions,
          &if(&1.emoji == emoji, do: %{&1 | count: &1.count + by, mine: !mine}, else: &1)
        )
    end
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="grid w-full max-w-md gap-2">
      <p class="w-fit rounded-lg bg-muted px-3 py-2 text-sm">
        {dgettext("examples", "The new kitchen opens on Monday. Breakfast is on us!")}
      </p>
      <.emoji_reactions
        id={"#{@id}-reactions"}
        reactions={@reactions}
        on_toggle="react"
        target={@myself}
      />
    </div>
    """
  end
end
