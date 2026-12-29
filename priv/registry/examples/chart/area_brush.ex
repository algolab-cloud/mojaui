defmodule MojaUI.Examples.Chart.AreaBrush do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Area to zoom in on")
  def description, do: dgettext("examples", "Calls day by day, April to June")

  @impl true
  def render(assigns) do
    {days, calls} = Enum.unzip(days())

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Day"), dgettext("examples", "Calls")],
        rows: Enum.zip_with([days, calls], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 24, top: 12},
          xAxis: %{
            type: "category",
            data: days,
            boundaryGap: false,
            axisLine: %{show: false},
            axisLabel: %{hideOverlap: true}
          },
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "line",
              data: calls,
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2},
              areaStyle: %{}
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
            class="h-72"
            fill="gradient"
            brush
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Drag the ends of the strip to see fewer days.")}
        </.card_footer>
      </.card>
    </div>
    """
  end

  # Made-up numbers: fewer at the weekend, and slow growth.
  defp days do
    for {date, i} <- Enum.with_index(Date.range(~D[2026-04-01], ~D[2026-06-30])) do
      weekend = if Date.day_of_week(date) > 5, do: 0.55, else: 1
      {day(date), round((60 + rem(i * i * 7 + i * 13, 43) + i * 0.6) * weekend)}
    end
  end

  defp day(date) do
    month =
      case date.month do
        4 -> dgettext("examples", "Apr")
        5 -> dgettext("examples", "May")
        6 -> dgettext("examples", "Jun")
      end

    "#{date.day} #{month}"
  end
end
