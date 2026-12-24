defmodule MojaUI.Examples.Chart.AreaGoal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Area with a goal")
  def description, do: dgettext("examples", "Calls answered, January to June")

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

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Month"), dgettext("examples", "Answered")],
        rows: Enum.zip_with([months, answered], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 16, top: 12, bottom: 0},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "line",
              data: answered,
              smooth: true,
              symbol: "none",
              areaStyle: %{opacity: 0.25},
              markLine: %{
                silent: true,
                symbol: "none",
                lineStyle: %{type: "dashed", color: "var(--foreground)"},
                label: %{
                  position: "insideStartTop",
                  formatter: dgettext("examples", "Goal: 550"),
                  color: "var(--foreground)"
                },
                data: [%{yAxis: 550}]
              }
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
            label={dgettext("examples", "Calls answered, January to June")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Over the goal of 550 since April.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
