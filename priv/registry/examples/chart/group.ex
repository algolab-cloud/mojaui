defmodule MojaUI.Examples.Chart.Group do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Two charts, one pointer")
  def description, do: dgettext("examples", "Calls and visitors, January to June")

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

    calls = [420, 510, 468, 590, 640, 702]
    visitors = [1240, 1810, 1530, 2260, 2410, 2950]

    # Two measures of different size: two charts, never two scales in one.
    assigns =
      assign(assigns,
        charts: [
          chart_of("calls", dgettext("examples", "Calls"), "var(--chart-1)", months, calls),
          chart_of(
            "visitors",
            dgettext("examples", "Visitors"),
            "var(--chart-3)",
            months,
            visitors
          )
        ]
      )

    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.card>
        <.card_header>
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
        </.card_header>
        <.card_content class="flex flex-col gap-4">
          <div :for={chart <- @charts} class="grid gap-1">
            <p class="text-sm font-medium">{chart.name}</p>
            <.chart
              id={"#{@id}-#{chart.key}"}
              class="h-32"
              group={"#{@id}-group"}
              fill="gradient"
              label={chart.name}
              headers={[dgettext("examples", "Month"), chart.name]}
              rows={chart.rows}
              options={chart.options}
            />
          </div>
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Point at a month in one: the other shows the same month.")}
        </.card_footer>
      </.card>
    </div>
    """
  end

  defp chart_of(key, name, color, months, values) do
    %{
      key: key,
      name: name,
      rows: Enum.zip_with([months, values], & &1),
      options: %{
        tooltip: %{trigger: "axis"},
        grid: %{left: 16, right: 16, top: 8, bottom: 6},
        xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
        yAxis: %{type: "value", splitNumber: 2, axisLabel: %{show: false}},
        series: [
          %{
            name: name,
            type: "line",
            data: values,
            color: color,
            smooth: true,
            symbol: "none",
            lineStyle: %{width: 2},
            areaStyle: %{}
          }
        ]
      }
    }
  end
end
