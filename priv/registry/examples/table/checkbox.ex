defmodule MojaUI.Examples.Table.Checkbox do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table

  @lines [{"INV001", "250.00"}, {"INV002", "150.00"}, {"INV003", "350.00"}]

  @impl true
  def title, do: dgettext("examples", "With a checkbox column")

  @impl true
  def description,
    do: dgettext("examples", "Rows that can be ticked, with the selection on the server.")

  # A native checkbox stands in for the `checkbox` component: the row carries
  # `data-state="selected"` and the table does the rest.
  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, selected: MapSet.new(["INV002"]))}

  @impl true
  def handle_event("toggle", %{"id" => id}, socket) do
    selected = socket.assigns.selected

    selected =
      if MapSet.member?(selected, id),
        do: MapSet.delete(selected, id),
        else: MapSet.put(selected, id)

    {:noreply, assign(socket, :selected, selected)}
  end

  def handle_event("toggle_all", _params, socket) do
    ids = for {id, _} <- @lines, do: id
    all? = Enum.all?(ids, &MapSet.member?(socket.assigns.selected, &1))
    {:noreply, assign(socket, :selected, if(all?, do: MapSet.new(), else: MapSet.new(ids)))}
  end

  @impl true
  def render(assigns) do
    ids = for {id, _} <- @lines, do: id

    assigns =
      assigns
      |> assign(:lines, @lines)
      |> assign(:all?, Enum.all?(ids, &MapSet.member?(assigns.selected, &1)))

    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.table>
        <.table_header>
          <.table_row>
            <.table_head class="w-10">
              <input
                type="checkbox"
                id="select-all"
                class="size-4 accent-primary"
                aria-label={dgettext("examples", "Select all rows")}
                checked={@all?}
                phx-click="toggle_all"
                phx-target={@myself}
              />
            </.table_head>
            <.table_head>{dgettext("examples", "Invoice")}</.table_head>
            <.table_head class="text-end">{dgettext("examples", "Amount")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row
            :for={{number, amount} <- @lines}
            data-state={MapSet.member?(@selected, number) && "selected"}
          >
            <.table_cell>
              <input
                type="checkbox"
                id={"select-" <> number}
                class="size-4 accent-primary"
                aria-label={dgettext("examples", "Select row %{number}", number: number)}
                checked={MapSet.member?(@selected, number)}
                phx-click="toggle"
                phx-value-id={number}
                phx-target={@myself}
              />
            </.table_cell>
            <.table_cell class="font-medium">{number}</.table_cell>
            <.table_cell class="text-end tabular-nums">{amount}</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
