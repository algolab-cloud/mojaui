defmodule MojaUI.Examples.Checkbox.Table do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Checkbox
  import MojaUI.Components.Table

  def title, do: dgettext("examples", "In a table")

  def description,
    do: dgettext("examples", "Rows are picked with a box each and one box for all of them.")

  def mount(socket), do: {:ok, assign(socket, tick: 0, picked: MapSet.new(["1"]))}

  def handle_event("pick", %{"row" => id}, socket) do
    picked = socket.assigns.picked

    picked =
      if MapSet.member?(picked, id), do: MapSet.delete(picked, id), else: MapSet.put(picked, id)

    {:noreply, assign(socket, :picked, picked)}
  end

  def handle_event("all", _params, socket) do
    picked = if MapSet.size(socket.assigns.picked) == 3, do: [], else: ["1", "2", "3"]
    {:noreply, assign(socket, :picked, MapSet.new(picked))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-md p-6">
      <.table>
        <.table_header>
          <.table_row>
            <.table_head class="w-8">
              <.checkbox
                id="checkbox-table-all"
                aria-label={dgettext("examples", "Select all rows")}
                checked={MapSet.size(@picked) == 3}
                indeterminate={MapSet.size(@picked) in 1..2}
                phx-click="all"
                phx-target={@myself}
              />
            </.table_head>
            <.table_head>{dgettext("examples", "Name")}</.table_head>
            <.table_head>{dgettext("examples", "Branch")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row
            :for={
              {id, name, branch} <- [
                {"1", "Amina Juma", dgettext("examples", "Central")},
                {"2", "Baraka Mushi", dgettext("examples", "North")},
                {"3", "Neema Kileo", dgettext("examples", "South")}
              ]
            }
            data-state={MapSet.member?(@picked, id) && "selected"}
          >
            <.table_cell>
              <.checkbox
                id={"checkbox-table-" <> id}
                aria-label={dgettext("examples", "Select %{name}", name: name)}
                checked={MapSet.member?(@picked, id)}
                phx-click="pick"
                phx-value-row={id}
                phx-target={@myself}
              />
            </.table_cell>
            <.table_cell class="font-medium">{name}</.table_cell>
            <.table_cell>{branch}</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
