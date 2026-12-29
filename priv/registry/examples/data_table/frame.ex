defmodule MojaUI.Examples.DataTable.Frame do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable
  import MojaUI.Components.Icon
  import MojaUI.Components.Input

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "In a frame")

  def description,
    do:
      dgettext(
        "examples",
        "The rows on a raised panel, with a toolbar above and the pager below."
      )

  def mount(socket) do
    table = TableQuery.new(page_size: 3, sort_keys: ~w(number customer amount))
    {:ok, assign(socket, table: table, term: "")}
  end

  def handle_event("search", %{"term" => term}, socket),
    do: {:noreply, socket |> assign(term: term) |> update(:table, &TableQuery.paginate(&1, 1))}

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  defp matching(term) do
    term = term |> String.trim() |> String.downcase()
    Enum.filter(orders(), &String.contains?(String.downcase(&1.customer <> &1.number), term))
  end

  defp orders do
    [
      %{id: 1, number: "ORD-104", customer: "Amina Juma", status: "paid", amount: 350_000},
      %{id: 2, number: "ORD-103", customer: "Baraka Mushi", status: "pending", amount: 120_000},
      %{id: 3, number: "ORD-102", customer: "Neema Kileo", status: "late", amount: 45_000},
      %{id: 4, number: "ORD-101", customer: "Juma Salim", status: "paid", amount: 980_500}
    ]
  end

  defp status(%{status: "paid"} = assigns),
    do: ~H|<.badge variant="success">{dgettext("examples", "Paid")}</.badge>|

  defp status(%{status: "pending"} = assigns),
    do: ~H|<.badge variant="warning">{dgettext("examples", "Pending")}</.badge>|

  defp status(assigns),
    do: ~H|<.badge variant="destructive-soft">{dgettext("examples", "Overdue")}</.badge>|

  defp money(amount),
    do: "TZS " <> (amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ","))

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="orders-frame"
        variant="frame"
        label={dgettext("examples", "Orders")}
        rows={matching(@term)}
        query={@table}
        on_sort="sort"
        on_page="page"
        target={@myself}
      >
        <:toolbar>
          <p class="me-auto text-sm font-medium">{dgettext("examples", "Orders")}</p>
          <form
            id="orders-frame-search"
            phx-change="search"
            phx-submit="search"
            phx-target={@myself}
          >
            <.input
              name="term"
              value={@term}
              size="sm"
              aria-label={dgettext("examples", "Search orders")}
              placeholder={dgettext("examples", "Search orders…")}
              autocomplete="off"
              phx-debounce="200"
              class="w-44"
            />
          </form>
          <.button variant="outline" size="sm"><.icon name="plus" />{dgettext("examples", "New order")}</.button>
        </:toolbar>
        <:col
          :let={o}
          label={dgettext("examples", "Order number")}
          sort_key="number"
          class="font-medium"
        >
          {o.number}
        </:col>
        <:col :let={o} label={dgettext("examples", "Customer")} sort_key="customer">
          {o.customer}
        </:col>
        <:col :let={o} label={dgettext("examples", "Status")}><.status status={o.status} /></:col>
        <:col :let={o} label={dgettext("examples", "Amount")} sort_key="amount" align="end">
          {money(o.amount)}
        </:col>
        <:empty title={dgettext("examples", "No order matches")} />
      </.data_table>
    </div>
    """
  end
end
