defmodule MojaUI.Examples.Chart.LineFlowing do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Line with flowing dashes")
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
    last_year = [380, 402, 431, 448, 470, 512]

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
              stroke: "flowing",
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2.5}
            },
            %{
              name: dgettext("examples", "Last year"),
              type: "line",
              data: last_year,
              color: "var(--muted-foreground)",
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 1.5}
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
          {dgettext("examples", "The dashes run for four seconds, and again under the pointer.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
