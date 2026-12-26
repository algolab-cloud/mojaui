defmodule MojaUI.Examples.DataTable.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable
  import MojaUI.Components.DropdownMenu
  import MojaUI.Components.DropdownMenuExtras
  import MojaUI.Components.Icon
  import MojaUI.Components.Input

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Sort, select and pages")

  def description,
    do:
      dgettext(
        "examples",
        "A filter, the columns to show, sorting, selection and pages, all on the server."
      )

  # The assign is `table`, because the docs page hands every example its URL as
  # `query`. Call it what you like.

  def mount(socket) do
    table = TableQuery.new(page_size: 5, sort_keys: ~w(number date amount))

    {:ok,
     assign(socket,
       tick: 0,
       table: table,
       invoices: invoices(),
       term: "",
       columns: ~w(status date amount)
     )}
  end

  # Another filter starts at its first page.
  def handle_event("filter", %{"term" => term}, socket),
    do: {:noreply, socket |> assign(term: term) |> update(:table, &TableQuery.paginate(&1, 1))}

  def handle_event("column", %{"value" => column, "checked" => checked}, socket) do
    columns = List.delete(socket.assigns.columns, column)
    {:noreply, assign(socket, columns: if(checked, do: [column | columns], else: columns))}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("select", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.select(&1, params))}

  # The keys come from the server's own query, cut to the rows the person sees.
  def handle_event("delete", _params, socket) do
    %{table: table, invoices: invoices, term: term} = socket.assigns
    shown = for invoice <- matching(invoices, term), do: invoice.id
    keys = table |> TableQuery.keep(shown) |> TableQuery.selected()
    invoices = Enum.reject(invoices, &(to_string(&1.id) in keys))

    {:noreply,
     assign(socket, invoices: invoices, table: TableQuery.select(table, %{"none" => ""}))}
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full flex-col gap-4 p-6">
      <div class="flex items-center gap-2">
        <form
          id="invoices-filter"
          phx-change="filter"
          phx-submit="filter"
          phx-target={@myself}
          class="min-w-0 flex-1"
        >
          <.input
            name="term"
            value={@term}
            aria-label={dgettext("examples", "Filter invoices")}
            placeholder={dgettext("examples", "Filter invoices…")}
            autocomplete="off"
            phx-debounce="200"
            class="max-w-xs"
          />
        </form>
        <.dropdown_menu id="invoices-columns">
          <.dropdown_menu_trigger>
            <.button variant="outline">
              {dgettext("examples", "Columns")}<.icon name="chevron-down" />
            </.button>
          </.dropdown_menu_trigger>
          <.dropdown_menu_content align="end">
            <.dropdown_menu_checkbox_item
              :for={{column, text} <- columns()}
              value={column}
              checked={column in @columns}
              on_change="column"
              target={@myself}
            >
              {text}
            </.dropdown_menu_checkbox_item>
          </.dropdown_menu_content>
        </.dropdown_menu>
      </div>
      <.data_table
        id="invoices"
        label={dgettext("examples", "Invoices")}
        rows={matching(@invoices, @term)}
        query={@table}
        on_sort="sort"
        on_page="page"
        on_select="select"
        target={@myself}
      >
        <:col :let={i} label={dgettext("examples", "Invoice")} sort_key="number" class="font-medium">
          {i.number}
        </:col>
        <:col :let={i} :if={"status" in @columns} label={dgettext("examples", "Status")}>
          <.badge variant={if i.paid, do: "secondary", else: "outline"}>
            {if i.paid, do: dgettext("examples", "Paid"), else: dgettext("examples", "Pending")}
          </.badge>
        </:col>
        <:col
          :let={i}
          :if={"date" in @columns}
          label={dgettext("examples", "Date")}
          sort_key="date"
        >
          {Calendar.strftime(i.date, "%d/%m/%Y")}
        </:col>
        <:col
          :let={i}
          :if={"amount" in @columns}
          label={dgettext("examples", "Amount")}
          sort_key="amount"
          align="end"
        >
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
        <:empty title={empty(@term)} />
      </.data_table>
    </div>
    """
  end

  defp columns do
    [
      {"status", dgettext("examples", "Status")},
      {"date", dgettext("examples", "Date")},
      {"amount", dgettext("examples", "Amount")}
    ]
  end

  defp empty(""), do: dgettext("examples", "No invoices yet")
  defp empty(_term), do: dgettext("examples", "No invoice matches")

  defp matching(invoices, term) do
    term = term |> String.trim() |> String.downcase()
    Enum.filter(invoices, &String.contains?(String.downcase(&1.number), term))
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
