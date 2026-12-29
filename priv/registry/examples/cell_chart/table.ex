defmodule MojaUI.Examples.CellChart.Table do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CellChart
  import MojaUI.Components.Table

  def title, do: dgettext("examples", "In a plain table")

  def description, do: dgettext("examples", "They work in any cell, also without a data table.")

  defp shops do
    [
      %{name: "Kariakoo", days: [30, 34, 31, 40, 44], change: 12, done: 91, score: 5},
      %{name: "Mwanza", days: [22, 21, 19, 18, 15], change: -8, done: 48, score: 2},
      %{name: "Arusha", days: [12, 12, 13, 12, 12], change: 0, done: 70, score: 4}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-2xl p-6">
      <.table label={dgettext("examples", "Shops")}>
        <.table_header>
          <.table_row>
            <.table_head scope="col">{dgettext("examples", "Shop")}</.table_head>
            <.table_head scope="col">{dgettext("examples", "Orders")}</.table_head>
            <.table_head scope="col" class="text-end">{dgettext("examples", "Change")}</.table_head>
            <.table_head scope="col">{dgettext("examples", "Goal")}</.table_head>
            <.table_head scope="col">{dgettext("examples", "Quality")}</.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row :for={shop <- shops()}>
            <.table_cell class="font-medium">{shop.name}</.table_cell>
            <.table_cell>
              <.cell_line points={shop.days} label={dgettext("examples", "Orders, last 5 days")} />
            </.table_cell>
            <.table_cell class="text-end"><.cell_change value={shop.change} /></.table_cell>
            <.table_cell><.cell_bar value={shop.done} max={100} target={80} /></.table_cell>
            <.table_cell><.cell_score value={shop.score} /></.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
