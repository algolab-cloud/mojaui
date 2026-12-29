defmodule MojaUI.Examples.CellChart.Heat do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.CellChart
  import MojaUI.Components.Table

  def title, do: dgettext("examples", "A heat table")

  def description,
    do: dgettext("examples", "Give every cell the same largest value, so the grounds compare.")

  defp hours do
    [
      {dgettext("examples", "Mon"), [4, 18, 31, 12]},
      {dgettext("examples", "Tue"), [6, 22, 27, 9]},
      {dgettext("examples", "Wed"), [3, 25, 38, 14]},
      {dgettext("examples", "Thu"), [0, 16, 29, 20]}
    ]
  end

  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-lg p-6">
      <.table label={dgettext("examples", "Orders by hour")} lines="none">
        <.table_header>
          <.table_row>
            <.table_head scope="col">{dgettext("examples", "Day")}</.table_head>
            <.table_head :for={hour <- ~w(08:00 11:00 14:00 17:00)} scope="col" class="text-end">
              {hour}
            </.table_head>
          </.table_row>
        </.table_header>
        <.table_body>
          <.table_row :for={{day, counts} <- hours()} class="hover:bg-transparent">
            <.table_cell>{day}</.table_cell>
            <.table_cell :for={count <- counts} class="p-1">
              <.cell_heat value={count} max={38} class="w-full" />
            </.table_cell>
          </.table_row>
        </.table_body>
      </.table>
    </div>
    """
  end
end
