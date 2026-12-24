defmodule MojaUI.Examples.Chart.AreaPercent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Stacked area, as shares")
  def description, do: dgettext("examples", "Share of the answered calls, by month")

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

    staff = [69, 68, 55, 59, 52, 50]
    # The two parts of a month are always 100.
    assistant = Enum.map(staff, &(100 - &1))

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Staff"),
          dgettext("examples", "Assistant")
        ],
        rows:
          Enum.zip_with([months, staff, assistant], fn [month, a, b] ->
            [month, "#{a}%", "#{b}%"]
          end),
        options: %{
          tooltip: %{trigger: "axis", valueKind: "percent"},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", max: 100, axisLabel: %{show: false}},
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
            label={dgettext("examples", "Share of the answered calls, by month")}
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
