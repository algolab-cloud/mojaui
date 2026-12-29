defmodule MojaUI.Examples.Chart.ComposedLastYear do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Area with a line for last year")
  def description, do: dgettext("examples", "Calls answered, against last year")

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

    this_year = [420, 510, 468, 590, 640, 702]
    last_year = [440, 525, 481, 498, 520, 552]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "This year"),
          dgettext("examples", "Last year")
        ],
        rows: Enum.zip_with([months, this_year, last_year], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "This year"),
              type: "line",
              data: this_year,
              fill: "gradient",
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2},
              areaStyle: %{}
            },
            %{
              name: dgettext("examples", "Last year"),
              type: "line",
              data: last_year,
              stroke: "dashed",
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2}
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-xl p-6">
      <.card>
        <.card_header>
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
        </.card_header>
        <.card_content>
          <.chart
            id={"#{@id}-chart"}
            class="h-56"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Above last year since April.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
