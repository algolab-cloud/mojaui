defmodule MojaUI.Examples.Chart.TooltipPlainBox do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Tooltip without a border")
  def description, do: dgettext("examples", "Answered and missed calls, January to June")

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

    answered = [420, 510, 468, 590, 640, 702]
    missed = [96, 142, 118, 71, 88, 52]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Answered"),
          dgettext("examples", "Missed")
        ],
        rows: Enum.zip_with([months, answered, missed], & &1),
        options: %{
          tooltip: %{
            trigger: "axis",
            backgroundColor: "var(--foreground)",
            borderWidth: 0,
            textStyle: %{color: "var(--background)"}
          },
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "line",
              data: answered,
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2}
            },
            %{
              name: dgettext("examples", "Missed"),
              type: "line",
              data: missed,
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
            label={dgettext("examples", "Answered and missed calls, January to June")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Dark on a light page, light on a dark one.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
