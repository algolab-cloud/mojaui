defmodule MojaUI.Examples.Chart.AreaGradient do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Area with a gradient")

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

    series = [{dgettext("examples", "Visitors"), [186, 305, 237, 73, 209, 214]}]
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
          tooltip: %{trigger: "axis"},
          xAxis: %{type: "category", data: months, boundaryGap: false},
          yAxis: %{type: "value"},
          series:
            Enum.map(series, fn {name, values} ->
              %{
                name: name,
                type: "line",
                data: values,
                smooth: true,
                symbol: "none",
                areaStyle: %{
                  opacity: 0.4,
                  color: %{
                    type: "linear",
                    x: 0,
                    y: 0,
                    x2: 0,
                    y2: 1,
                    colorStops: [
                      %{offset: 0, color: "var(--chart-1)"},
                      %{offset: 1, color: "var(--background)"}
                    ]
                  }
                }
              }
            end)
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Visitors per month, gradient fill")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
