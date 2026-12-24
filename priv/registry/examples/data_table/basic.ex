defmodule MojaUI.Examples.DataTable.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Sort, select and pages")

  def description,
    do: dgettext("examples", "Sorting, selection, pages and a bulk action, all on the server.")

  # The assign is `table`, because the docs page hands every example its URL as
  # `query`. Call it what you like.

  def mount(socket) do
    table = TableQuery.new(page_size: 5, sort_keys: ~w(number date amount))
    {:ok, assign(socket, tick: 0, table: table, invoices: invoices())}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  # The keys come from the server's own query, cut to the rows that exist.
  def handle_event("delete", _params, socket) do
    %{table: table, invoices: invoices} = socket.assigns
    keys = table |> TableQuery.keep(Enum.map(invoices, & &1.id)) |> TableQuery.selected()
    invoices = Enum.reject(invoices, &(to_string(&1.id) in keys))

    {:noreply,
     assign(socket, invoices: invoices, table: TableQuery.select(table, %{"none" => ""}))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="invoices"
        label={dgettext("examples", "Invoices")}
        rows={@invoices}
        query={@table}
        on_sort="sort"
        on_page="page"
        on_select="select"
        target={@myself}
      >
        <:col :let={i} label={dgettext("examples", "Invoice")} sort_key="number" class="font-medium">
          {i.number}
        </:col>
        <:col :let={i} label={dgettext("examples", "Status")}>
          <.badge variant={if i.paid, do: "secondary", else: "outline"}>
            {if i.paid, do: dgettext("examples", "Paid"), else: dgettext("examples", "Pending")}
          </.badge>
        </:col>
        <:col :let={i} label={dgettext("examples", "Date")} sort_key="date">
          {Calendar.strftime(i.date, "%d/%m/%Y")}
        </:col>
        <:col :let={i} label={dgettext("examples", "Amount")} sort_key="amount" align="end">
          {i.amount}.00
        </:col>
        <:bulk>
          <.button
            variant="outline"
            size="sm"
            phx-click={JS.push("delete") |> JS.focus(to: "#invoices-select-all")}
            phx-target={@myself}
          >
            {dgettext("examples", "Delete")}
          </.button>
        </:bulk>
        <:empty title={dgettext("examples", "No invoices yet")} />
      </.data_table>
    </div>
    """
  end

  defp invoices do
    for {amount, n} <-
          Enum.with_index([250, 150, 350, 450, 90, 550, 200, 300, 1200, 75, 640, 180], 1) do
      %{
        id: n,
        number: "INV" <> String.pad_leading("#{n}", 3, "0"),
        paid: rem(n, 3) != 0,
        date: Date.add(~D[2026-01-05], rem(n * 37, 100)),
        amount: amount
      }
    end
  end
end
