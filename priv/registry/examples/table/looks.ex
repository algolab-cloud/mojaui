defmodule MojaUI.Examples.Table.Looks do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Table

  def title, do: dgettext("examples", "Low rows under a heading that stays")

  def description,
    do: dgettext("examples", "Low, shaded rows that scroll under their heading.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg overflow-hidden rounded-md border">
      <.table
        size="sm"
        striped
        sticky
        lines="none"
        container_class="max-h-56"
        label={dgettext("examples", "Orders")}
      >
        <.table_header>
          <.table_row class="hover:bg-transparent">
            <.table_head class="ps-4">{dgettext("examples", "Order number")}</.table_head>
            <.table_head class="pe-4 text-end">{dgettext("examples", "Amount")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row :for={n <- 1..14}>
            <.table_cell class="ps-4">{"A-#{1040 + n}"}</.table_cell>
            <.table_cell class="pe-4 text-end tabular-nums">
              {rem(n * 37, 90) + 10}{",000"}
            </.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
