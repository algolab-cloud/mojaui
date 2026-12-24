defmodule MojaUI.Examples.Chart.AreaStacked do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Stacked area")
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

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Staff"),
          dgettext("examples", "Assistant")
        ],
        rows: Enum.zip_with([months, staff, assistant], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Staff"),
              type: "line",
              data: staff,
              stack: "calls",
              smooth: true,
              symbol: "none",
              areaStyle: %{opacity: 0.35}
            },
            %{
              name: dgettext("examples", "Assistant"),
              type: "line",
              data: assistant,
              stack: "calls",
              smooth: true,
              symbol: "none",
              areaStyle: %{opacity: 0.35}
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
            label={dgettext("examples", "Answered calls, by staff and by the assistant")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The assistant took half of the calls in June.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
