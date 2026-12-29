defmodule MojaUI.Examples.Sortable.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Sortable

  def title, do: dgettext("examples", "Looks")

  def description,
    do:
      dgettext(
        "examples",
        "One box with lines, a grip at the end and a line for the new place; and a plain row."
      )

  @impl true
  def update(assigns, socket) do
    {:ok,
     socket
     |> assign(assigns)
     |> assign_new(:columns, fn ->
       [
         %{id: "name", name: dgettext("examples", "Name")},
         %{id: "phone", name: dgettext("examples", "Phone")},
         %{id: "town", name: dgettext("examples", "Town")},
         %{id: "balance", name: dgettext("examples", "Balance")}
       ]
     end)}
  end

  @impl true
  def handle_event("reorder", params, socket),
    do: {:noreply, update(socket, :columns, &reorder(&1, params))}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="mx-auto grid w-full max-w-md gap-6">
      <.sortable
        id="lines"
        label={dgettext("examples", "Columns")}
        variant="lines"
        handle="end"
        indicator="line"
        on_change="reorder"
        target={@myself}
      >
        <:item :for={column <- @columns} value={column.id} label={column.name}>
          {column.name}
        </:item>
      </.sortable>
      <.sortable
        id="row"
        label={dgettext("examples", "Columns, side by side")}
        layout="row"
        size="sm"
        on_change="reorder"
        target={@myself}
      >
        <:item :for={column <- @columns} value={column.id} label={column.name}>
          {column.name}
        </:item>
      </.sortable>
    </div>
    """
  end
end
