defmodule MojaUI.Examples.Table.Basic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table

  @invoices [
    {"INV001", "Paid", "Credit card", "250.00"},
    {"INV002", "Pending", "Bank transfer", "150.00"},
    {"INV003", "Unpaid", "Bank transfer", "350.00"},
    {"INV004", "Paid", "Credit card", "450.00"}
  ]

  @impl true
  def title, do: dgettext("examples", "Basic")

  def description,
    do: dgettext("examples", "Rows of records with their amounts at the end of the line.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :invoices, @invoices)

    ~H"""
    <div id={@id} class="p-6">
      <.table label={dgettext("examples", "Recent invoices")}>
        <.table_header>
          <.table_row>
            <.table_head class="w-[100px]">{dgettext("examples", "Invoice")}</.table_head>
            <.table_head>{dgettext("examples", "Status")}</.table_head>
            <.table_head class="hidden sm:table-cell">{dgettext("examples", "Method")}</.table_head>
            <.table_head class="text-end">{dgettext("examples", "Amount")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row :for={{number, status, method, amount} <- @invoices}>
            <.table_cell class="font-medium">{number}</.table_cell>
            <.table_cell>{status(status)}</.table_cell>
            <.table_cell class="hidden sm:table-cell">{method(method)}</.table_cell>
            <.table_cell class="text-end tabular-nums">{amount}</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end

  defp status("Paid"), do: dgettext("examples", "Paid")
  defp status("Pending"), do: dgettext("examples", "Pending")
  defp status("Unpaid"), do: dgettext("examples", "Unpaid")

  defp method("Credit card"), do: dgettext("examples", "Credit card")
  defp method("Bank transfer"), do: dgettext("examples", "Bank transfer")
end
