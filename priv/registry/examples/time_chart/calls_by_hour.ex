defmodule MojaUI.Examples.TimeChart.CallsByHour do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.TimeChart

  def title, do: dgettext("examples", "Calls by hour")

  def description,
    do: dgettext("examples", "Stacked bars over time with a limit line.")

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.time_chart
        id={"#{@id}-chart"}
        title={dgettext("examples", "Today's calls by hour")}
        x_label={dgettext("examples", "Hour")}
        every={2}
        note={dgettext("examples", "Calls")}
        series={[
          %{name: dgettext("examples", "Staff"), color: "chart-1"},
          %{name: dgettext("examples", "AI"), color: "chart-3"},
          %{name: dgettext("examples", "Missed"), color: "destructive", hatch: true}
        ]}
        data={[
          %{label: "08", values: [2, 1, 0]},
          %{label: "09", values: [5, 3, 1]},
          %{label: "10", values: [7, 5, 2]},
          %{label: "11", values: [6, 6, 1]},
          %{label: "12", values: [4, 4, 3]},
          %{label: "13", values: [3, 5, 2]},
          %{label: "14", values: [6, 7, 1]},
          %{label: "15", values: [8, 6, 0]},
          %{label: "16", values: [5, 4, 1]},
          %{label: "17", values: [2, 3, 0]}
        ]}
        cap={%{value: 16, label: dgettext("examples", "16 channels")}}
      />
    </div>
    """
  end
end
