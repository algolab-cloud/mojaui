defmodule MojaUI.Examples.DataTable.Detail do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  alias MojaUI.TableQuery

  def title, do: dgettext("examples", "A detail under a row")

  def description,
    do: dgettext("examples", "A button on each row opens a line under it with the rest.")

  def mount(socket), do: {:ok, assign(socket, table: TableQuery.new(expanded: [1]))}

  def handle_event("expand", params, socket),
    do: {:noreply, update(socket, :table, &TableQuery.expand(&1, params))}

  defp lines(order) do
    delivery = 5_000

    [
      {dgettext("examples", "Goods"), order.amount - delivery},
      {dgettext("examples", "Delivery"), delivery}
    ]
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
        id="orders-detail"
        label={dgettext("examples", "Orders")}
        rows={orders()}
        query={@table}
        on_expand="expand"
        target={@myself}
      >
        <:col :let={o} label={dgettext("examples", "Order number")} class="font-medium">
          {o.number}
        </:col>
        <:col :let={o} label={dgettext("examples", "Customer")}>{o.customer}</:col>
        <:col :let={o} label={dgettext("examples", "Status")}><.status status={o.status} /></:col>
        <:col :let={o} label={dgettext("examples", "Amount")} align="end">{money(o.amount)}</:col>
        <:detail :let={o}>
          <dl class="grid gap-2 text-sm">
            <div :for={{text, amount} <- lines(o)} class="flex justify-between gap-4">
              <dt class="text-muted-foreground">{text}</dt>
              <dd class="tabular-nums">{money(amount)}</dd>
            </div>
          </dl>
        </:detail>
      </.data_table>
    </div>
    """
  end
end
