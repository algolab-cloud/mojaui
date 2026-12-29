defmodule MojaUI.Examples.Chart.ComposedGoal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Stacked bars with a goal")
  def description, do: dgettext("examples", "Answered calls, by staff and by the assistant")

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

    staff = [290, 345, 258, 350, 335, 354]
    assistant = [130, 165, 210, 240, 305, 348]
    goal = [450, 475, 500, 525, 550, 575]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Staff"),
          dgettext("examples", "Assistant"),
          dgettext("examples", "Goal")
        ],
        rows: Enum.zip_with([months, staff, assistant, goal], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Staff"),
              type: "bar",
              data: staff,
              stack: "calls",
              barCategoryGap: "30%",
              itemStyle: %{borderColor: "var(--card)", borderWidth: 1, borderRadius: 4}
            },
            %{
              name: dgettext("examples", "Assistant"),
              type: "bar",
              data: assistant,
              stack: "calls",
              fill: "hatched",
              itemStyle: %{borderRadius: 4}
            },
            %{
              name: dgettext("examples", "Goal"),
              type: "line",
              data: goal,
              color: "var(--foreground)",
              step: "middle",
              symbol: "none",
              stroke: "dashed",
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
            class="h-64"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Over the goal since April, with the help of the assistant.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
