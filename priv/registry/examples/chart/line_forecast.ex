defmodule MojaUI.Examples.Chart.LineForecast do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Line with a forecast")
  def description, do: dgettext("examples", "Calls answered, and what we expect")

  @impl true
  def render(assigns) do
    months = [
      dgettext("examples", "Jan"),
      dgettext("examples", "Feb"),
      dgettext("examples", "Mar"),
      dgettext("examples", "Apr"),
      dgettext("examples", "May"),
      dgettext("examples", "Jun"),
      dgettext("examples", "Jul"),
      dgettext("examples", "Aug")
    ]

    answered = [420, 510, 468, 590, 640, 702, nil, nil]
    # It starts on the last known month, so the two lines meet.
    expected = [nil, nil, nil, nil, nil, 702, 745, 790]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Answered"),
          dgettext("examples", "Expected")
        ],
        rows: Enum.zip_with([months, answered, expected], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          legend: %{show: false},
          grid: %{left: 16, right: 16, top: 12, bottom: 0},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "line",
              data: answered,
              symbol: "none",
              lineStyle: %{width: 2}
            },
            %{
              name: dgettext("examples", "Expected"),
              type: "line",
              data: expected,
              symbol: "none",
              color: "var(--chart-1)",
              lineStyle: %{width: 2, type: "dashed"}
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
            label={dgettext("examples", "Calls answered, and what we expect")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "About 790 calls expected in August.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
