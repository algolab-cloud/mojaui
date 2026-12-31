defmodule MojaUI.Examples.DataTable.Export do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  alias MojaUI.{TableExport, TableQuery}

  @customers ~w(Amina Baraka Chausiku Daudi Eshe Faraji Goma Hadija)

  def title, do: dgettext("examples", "An Excel or CSV file")

  def description,
    do:
      dgettext(
        "examples",
        "The file has the rows that the filters show, on every page, or only the chosen ones. The columns are those of the view."
      )

  def mount(socket) do
    table =
      TableQuery.new(page_size: 6, sort_by: "date", sort_dir: "desc", sort_keys: ~w(date amount))

    {:ok, assign(socket, table: table, invoices: invoices())}
  end

  def handle_event("export", params, socket) do
    %{table: table, invoices: invoices} = socket.assigns
    rows = TableExport.rows(invoices, table, params, columns())
    columns = TableExport.columns(columns(), table)
    {:noreply, TableExport.push(socket, params, rows, columns, name: "invoices")}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  def handle_event("filter", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.filter(&1, params))}

  def handle_event("view", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.view(&1, params))}

  # What stands in the file: the plain number and the date, where the page shows "TZS" and a badge.
  defp columns do
    [
      %{key: "number", label: dgettext("examples", "Invoice")},
      %{key: "customer", label: dgettext("examples", "Customer")},
      %{key: "date", label: dgettext("examples", "Date")},
      %{key: "paid", label: dgettext("examples", "Status"), value: &status(&1.paid)},
      %{key: "amount", label: dgettext("examples", "Amount")}
    ]
  end

  defp invoices do
    for n <- 1..32 do
      %{
        id: n,
        number: "INV-#{1000 + n}",
        customer: Enum.at(@customers, rem(n * 3, 8)),
        date: Date.add(~D[2026-11-01], n),
        paid: rem(n * 7, 4) != 0,
        amount: rem(n * 7919, 90) * 2_500 + 15_000
      }
    end
  end

  defp status(true), do: dgettext("examples", "Paid")
  defp status(false), do: dgettext("examples", "Waiting")

  defp money(amount),
    do: "TZS " <> (amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ","))

  def render(assigns) do
    ~H"""
    <div id={@id} class="min-h-110 w-full p-6">
      <.data_table
        id="invoices-file"
        label={dgettext("examples", "Invoices")}
        rows={@invoices}
        query={@table}
        on_export="export"
        on_view="view"
        on_filter="filter"
        on_sort="sort"
        on_page="page"
        on_select="select"
        target={@myself}
      >
        <:col :let={i} label={dgettext("examples", "Invoice")} key="number" always>{i.number}</:col>
        <:col :let={i} label={dgettext("examples", "Customer")} key="customer" filter="text">
          {i.customer}
        </:col>
        <:col :let={i} label={dgettext("examples", "Date")} sort_key="date">
          <span class="tabular-nums">{Date.to_iso8601(i.date)}</span>
        </:col>
        <:col :let={i} label={dgettext("examples", "Status")} key="paid">
          <.badge variant={if i.paid, do: "outline", else: "secondary"}>{status(i.paid)}</.badge>
        </:col>
        <:col :let={i} label={dgettext("examples", "Amount")} sort_key="amount" align="end">
          {money(i.amount)}
        </:col>
      </.data_table>
    </div>
    """
  end
end
