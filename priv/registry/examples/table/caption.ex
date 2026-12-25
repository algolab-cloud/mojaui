defmodule MojaUI.Examples.Table.Caption do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table

  @lines [{"INV001", "250.00"}, {"INV002", "150.00"}, {"INV003", "350.00"}]

  @impl true
  def title, do: dgettext("examples", "With a caption")

  @impl true
  def description,
    do: dgettext("examples", "A caption names the table for everyone.")

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :lines, @lines)

    ~H"""
    <div id={@id} class="w-full max-w-lg">
      <.table label={dgettext("examples", "Recent invoices")}>
        <.table_caption>{dgettext("examples", "A list of your recent invoices")}</.table_caption>
        <.table_header>
          <.table_row>
            <.table_head class="w-[100px]">{dgettext("examples", "Invoice")}</.table_head>
            <.table_head class="text-end">{dgettext("examples", "Amount")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row :for={{number, amount} <- @lines}>
            <.table_cell class="font-medium">{number}</.table_cell>
            <.table_cell class="text-end tabular-nums">{amount}</.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
