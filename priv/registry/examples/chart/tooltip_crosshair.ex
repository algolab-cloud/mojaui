defmodule MojaUI.Examples.Chart.TooltipCrosshair do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Tooltip with a crosshair")

  @impl true
  def render(assigns) do
    months = [
      dgettext("examples", "Jan"),
      dgettext("examples", "Feb"),
      dgettext("examples", "Mar"),
      dgettext("examples", "Apr"),
      dgettext("examples", "May"),
      dgettext("examples", "Jun")
    ]

    series = [
      {dgettext("examples", "Desktop"), [186, 305, 237, 73, 209, 214]},
      {dgettext("examples", "Mobile"), [80, 200, 120, 190, 130, 140]}
    ]

    x_label = dgettext("examples", "Month")

    assigns =
      assign(assigns,
        headers: [x_label | Enum.map(series, &elem(&1, 0))],
        rows:
          months
          |> Enum.with_index()
          |> Enum.map(fn {month, i} ->
            [month | Enum.map(series, fn {_, v} -> Enum.at(v, i) end)]
          end),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "cross", label: %{show: false}}},
          xAxis: %{type: "category", data: months},
          yAxis: %{type: "value"},
          legend: %{bottom: 0},
          grid: %{bottom: 40},
          series:
            Enum.map(series, fn {name, values} ->
              %{name: name, type: "line", data: values, symbol: "none", lineStyle: %{width: 2}}
            end)
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Visitors by device, crosshair")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
