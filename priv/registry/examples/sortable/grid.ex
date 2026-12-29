defmodule MojaUI.Examples.Sortable.Grid do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Icon
  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Tiles")

  def description,
    do: dgettext("examples", "Tiles that wrap; a wide one takes the room of two.")

  @impl true
  def update(assigns, socket),
    do: {:ok, socket |> assign(assigns) |> assign_new(:tiles, &tiles/0)}

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :tiles, &reorder(&1, params))}

  defp tiles do
    [
      %{id: "sales", icon: "chart-column", name: dgettext("examples", "Sales"), wide: true},
      %{id: "orders", icon: "shopping-cart", name: dgettext("examples", "Orders"), wide: false},
      %{id: "people", icon: "users", name: dgettext("examples", "People"), wide: false},
      %{id: "files", icon: "folder", name: dgettext("examples", "Files"), wide: false},
      %{id: "messages", icon: "mail", name: dgettext("examples", "Messages"), wide: false},
      %{id: "stock", icon: "package", name: dgettext("examples", "Stock"), wide: true}
    ]
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto w-full max-w-xl">
      <.sortable
        id="tiles"
        label={dgettext("examples", "Tiles")}
        layout="grid"
        handle="item"
        indicator="gap"
        list_class="grid-cols-2 gap-3 sm:grid-cols-4"
        on_change="reorder"
        target={@myself}
      >
        <:item
          :for={tile <- @tiles}
          value={tile.id}
          label={tile.name}
          class={["min-h-24 items-start", tile.wide && "col-span-2"]}
        >
          <.icon name={tile.icon} class="mb-3 text-muted-foreground" />
          <p class="truncate font-medium">{tile.name}</p>
        </:item>
      </.sortable>
    </div>
    """
  end
end
