defmodule MojaUI.Examples.TimeChart.Hover do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.TimeChart

  def title, do: dgettext("examples", "A panel on hover")

  def description,
    do:
      dgettext(
        "examples",
        "The columns grow when the chart first shows. Rest the pointer on one to read it."
      )

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.time_chart
        id={"#{@id}-chart"}
        animate
        values="hover"
        hover="dim"
        title={dgettext("examples", "Today's calls by hour")}
        x_label={dgettext("examples", "Hour")}
        every={2}
        series={[
          %{name: dgettext("examples", "Staff"), color: "chart-1"},
          %{name: dgettext("examples", "Missed"), color: "chart-2", hatch: true}
        ]}
        data={
          for {staff, missed, i} <- [
                {2, 1, 8},
                {5, 0, 9},
                {9, 2, 10},
                {12, 3, 11},
                {7, 1, 12},
                {4, 0, 13},
                {8, 2, 14},
                {11, 1, 15},
                {6, 1, 16},
                {3, 0, 17}
              ],
              do: %{label: String.pad_leading("#{i}", 2, "0"), values: [staff, missed]}
        }
      />
    </div>
    """
  end
end
