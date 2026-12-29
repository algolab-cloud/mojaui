defmodule MojaUI.Examples.Chart.HeatmapSteps do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Heatmap in steps")
  def description, do: dgettext("examples", "Calls by day and hour")

  @impl true
  def render(assigns) do
    days = [
      dgettext("examples", "Mon"),
      dgettext("examples", "Tue"),
      dgettext("examples", "Wed"),
      dgettext("examples", "Thu"),
      dgettext("examples", "Fri"),
      dgettext("examples", "Sat"),
      dgettext("examples", "Sun")
    ]

    hours = Enum.map(8..18, &String.pad_leading("#{&1}", 2, "0"))
    # Made-up numbers: busy in the morning and after four, quiet at the weekend.
    calls =
      for {_, d} <- Enum.with_index(days) do
        for h <- 8..18 do
          peak = 34 - 5 * min(abs(h - 10), abs(h - 16))
          round(max(peak + rem(d * 7 + h * 5, 9), 2) * if(d > 4, do: 0.35, else: 1))
        end
      end

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Day") | hours],
        rows: Enum.zip_with(days, calls, &[&1 | &2]),
        options: %{
          tooltip: %{trigger: "item"},
          grid: %{left: 8, right: 0, top: 8, bottom: 44},
          xAxis: %{
            type: "category",
            data: hours,
            axisLine: %{show: false},
            splitLine: %{show: false}
          },
          yAxis: %{
            type: "category",
            data: days,
            inverse: true,
            axisLine: %{show: false},
            splitLine: %{show: false}
          },
          visualMap: %{
            type: "piecewise",
            itemWidth: 12,
            itemHeight: 12,
            itemGap: 10,
            text: nil,
            showLabel: true,
            pieces: [
              %{lt: 15, label: "0–14"},
              %{gte: 15, lt: 25, label: "15–24"},
              %{gte: 25, lt: 35, label: "25–34"},
              %{gte: 35, label: "35+"}
            ]
          },
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "heatmap",
              data:
                for(
                  {day, row} <- Enum.zip(days, calls),
                  {hour, value} <- Enum.zip(hours, row),
                  do: [hour, day, value]
                ),
              color: "var(--chart-3)"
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
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Four steps are easier to name than a sliding scale.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
