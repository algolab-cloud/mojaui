defmodule MojaUI.Examples.DataTable.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Badge
  import MojaUI.Components.DataTable

  def title, do: dgettext("examples", "Dense, striped and lined")

  def description,
    do: dgettext("examples", "Low rows with shade, lines between the cells, or no lines.")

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
    <div id={@id} class="grid w-full gap-8 p-6">
      <.data_table
        id="orders-striped"
        size="sm"
        striped
        lines="none"
        label={dgettext("examples", "Striped orders")}
        rows={orders()}
      >
        <:col :let={o} label={dgettext("examples", "Order number")} class="font-medium">
          {o.number}
        </:col>
        <:col :let={o} label={dgettext("examples", "Customer")}>{o.customer}</:col>
        <:col :let={o} label={dgettext("examples", "Status")}><.status status={o.status} /></:col>
        <:col :let={o} label={dgettext("examples", "Amount")} align="end">{money(o.amount)}</:col>
      </.data_table>
      <.data_table
        id="orders-cells"
        lines="cells"
        label={dgettext("examples", "Orders with cell lines")}
        rows={orders()}
      >
        <:col :let={o} label={dgettext("examples", "Order number")} class="font-medium">
          {o.number}
        </:col>
        <:col :let={o} label={dgettext("examples", "Customer")}>{o.customer}</:col>
        <:col :let={o} label={dgettext("examples", "Status")}><.status status={o.status} /></:col>
        <:col :let={o} label={dgettext("examples", "Amount")} align="end">{money(o.amount)}</:col>
      </.data_table>
    </div>
    """
  end
end
