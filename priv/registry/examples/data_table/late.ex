defmodule MojaUI.Examples.DataTable.Late do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.Button
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "Late invoices stay on top")

  def description,
    do:
      dgettext(
        "examples",
        "A pinned row is on every page. The late ones start pinned, and every row can be pinned or let go."
      )

  def mount(socket) do
    late = for %{id: id, late: true} <- invoices(), into: %{}, do: {id, "top"}

    query =
      TableQuery.new(
        page_size: 4,
        sort_by: "due",
        sort_keys: ~w(number due amount),
        pins: late
      )

    {:ok, assign(socket, table: query)}
  end

  def handle_event("sort", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.sort(&1, params))}

  def handle_event("page", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.paginate(&1, params))}

  def handle_event("pin", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.pin(&1, params))}

  defp invoices do
    for {amount, n} <-
          Enum.with_index([84, 260, 145, 90, 320, 75, 410, 130, 55, 220], 1) do
      %{
        id: n,
        number: "INV-#{200 + n}",
        due: Date.add(~D[2026-03-02], n * 3),
        amount: amount * 1000,
        late: n in [1, 2]
      }
    end
  end

  defp money(amount),
    do: "TZS " <> (amount |> Integer.to_string() |> String.replace(~r/\B(?=(\d{3})+$)/, ","))

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full p-6">
      <.data_table
        id="late"
        label={dgettext("examples", "Late invoices")}
        rows={invoices()}
        query={@table}
        on_sort="sort"
        on_page="page"
        target={@myself}
      >
        <:col
          :let={i}
          label={dgettext("examples", "Invoice")}
          sort_key="number"
          class="font-medium"
        >
          {i.number}
        </:col>
        <:col :let={i} label={dgettext("examples", "Status")}>
          <.badge variant={if i.late, do: "destructive-soft", else: "secondary"}>
            {if i.late, do: dgettext("examples", "Overdue"), else: dgettext("examples", "Pending")}
          </.badge>
        </:col>
        <:col :let={i} label={dgettext("examples", "Due")} sort_key="due">
          {Calendar.strftime(i.due, "%d/%m/%Y")}
        </:col>
        <:col :let={i} label={dgettext("examples", "Amount")} sort_key="amount" align="end">
          {money(i.amount)}
        </:col>
        <:action :let={i}>
          <.button
            id={"late-pin-#{i.id}"}
            variant="ghost"
            size="xs"
            phx-click="pin"
            phx-target={@myself}
            phx-value-id={i.id}
            phx-value-to={if TableQuery.pinned(@table, i.id), do: "none", else: "top"}
            aria-labelledby={"late-pin-#{i.id} late-row-#{i.id}-title"}
          >
            {if TableQuery.pinned(@table, i.id),
              do: dgettext("examples", "Unpin"),
              else: dgettext("examples", "Pin")}
          </.button>
        </:action>
      </.data_table>
    </div>
    """
  end
end
