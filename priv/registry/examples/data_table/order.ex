defmodule MojaUI.Examples.DataTable.Order do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Rows and columns in your own order")

  def description,
    do:
      dgettext(
        "examples",
        "Drag a grip, or press Space on it and use the arrow keys. The order that is already packed stays first: the server refuses another one."
      )

  def mount(socket) do
    query = TableQuery.new(sort_keys: ~w(customer items), unsort: true)
    {:ok, assign(socket, table: query, orders: orders(), refused: false)}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  # The "Table view" button and the grips of the headings send the same event.
  def handle_event("view", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.view(&1, params))}

  def handle_event("order", params, socket) do
    orders = TableQuery.reorder(socket.assigns.orders, params)

    if hd(orders).packed,
      do: {:noreply, assign(socket, orders: orders, refused: false)},
      else: {:noreply, assign(socket, refused: true)}
  end

  defp orders do
    [
      %{id: 1, customer: "Amina Juma", town: "Arusha", items: 4, packed: true},
      %{id: 2, customer: "Baraka Mushi", town: "Moshi", items: 12, packed: false},
      %{id: 3, customer: "Neema Komba", town: "Dodoma", items: 1, packed: false},
      %{id: 4, customer: "Juma Said", town: "Tanga", items: 7, packed: false},
      %{id: 5, customer: "Rehema Ali", town: "Mbeya", items: 3, packed: false}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-3 p-6">
      <.data_table
        id="orders"
        label={dgettext("examples", "Orders to pack")}
        rows={@orders}
        query={@table}
        columns_movable
        resizable
        on_order="order"
        on_view="view"
        on_sort="sort"
        target={@myself}
      >
        <:col :let={o} label={dgettext("examples", "Customer")} sort_key="customer">
          {o.customer}
        </:col>
        <:col :let={o} label={dgettext("examples", "Town")} key="town">{o.town}</:col>
        <:col :let={o} label={dgettext("examples", "Status")} key="status">
          <.badge variant={if o.packed, do: "outline", else: "secondary"}>
            {if o.packed, do: dgettext("examples", "Packed"), else: dgettext("examples", "Waiting")}
          </.badge>
        </:col>
        <:col :let={o} label={dgettext("examples", "Items")} sort_key="items" align="end">
          {o.items}
        </:col>
      </.data_table>
      <p id="orders-refused" role="status" class="min-h-5 text-sm text-destructive">
        {if @refused, do: dgettext("examples", "The packed order stays first.")}
      </p>
    </div>
    """
  end
end
