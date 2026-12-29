defmodule MojaUI.Examples.Sortable.WholeItem do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Hold it anywhere")

  def description,
    do:
      dgettext(
        "examples",
        "The whole row is the grip, and its button still works. The first one stays where it is."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:songs, fn ->
       [
         %{id: 1, name: dgettext("examples", "Opening words"), fixed: true},
         %{id: 2, name: dgettext("examples", "Morning song"), fixed: false},
         %{id: 3, name: dgettext("examples", "News in brief"), fixed: false},
         %{id: 4, name: dgettext("examples", "Listeners call in"), fixed: false}
       ]
     end)}
  end

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :songs, &reorder(&1, params))}

  def handle_event("remove", %{"id" => id}, socket),
    do:
      {:noreply, update(socket, :songs, fn songs -> Enum.reject(songs, &("#{&1.id}" == id)) end)}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto w-full max-w-md">
      <.sortable
        id="songs"
        label={dgettext("examples", "Programme")}
        handle="item"
        on_change="reorder"
        target={@myself}
      >
        <:item :for={song <- @songs} value={song.id} label={song.name} disabled={song.fixed}>
          <span class="flex items-center gap-2">
            <span class="flex-1 truncate">{song.name}</span>
            <.icon :if={song.fixed} name="lock" class="text-muted-foreground" />
            <.button
              :if={!song.fixed}
              variant="ghost"
              size="icon-sm"
              phx-click="remove"
              phx-value-id={song.id}
              phx-target={@myself}
              label={dgettext("examples", "Remove %{name}", name: song.name)}
            >
              <.icon name="x" />
            </.button>
          </span>
        </:item>
        <:empty>{dgettext("examples", "Nothing planned.")}</:empty>
      </.sortable>
    </div>
    """
  end
end
