defmodule MojaUI.Examples.Chart.HeatmapYear do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Heatmap of a year")
  def description, do: dgettext("examples", "Orders on each day of 2026")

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

    dates = Date.range(~D[2026-01-01], ~D[2026-12-31])
    # Made-up numbers: a quiet start, a busy end of the year, closed on Sunday.
    orders =
      for {date, i} <- Enum.with_index(dates), into: %{} do
        weekday = Date.day_of_week(date)
        busy = 3 + i / 25 + weekday + rem(i * 7 + div(i, 9) * 3, 5)
        {date, if(weekday == 7, do: 0, else: round(busy))}
      end

    monday = Date.beginning_of_week(~D[2026-01-01])
    weeks = for n <- 0..52, do: Date.add(monday, n * 7)

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Week from") | days],
        rows:
          Enum.map(weeks, fn week ->
            [Date.to_iso8601(week) | Enum.map(0..6, &orders[Date.add(week, &1)])]
          end),
        options: %{
          tooltip: %{trigger: "item"},
          calendar: %{
            range: "2026",
            cellSize: ["auto", 15],
            left: 48,
            # The names start with Sunday, whichever day the week starts with.
            dayLabel: %{nameMap: [List.last(days) | Enum.drop(days, -1)]}
          },
          visualMap: %{
            left: 48,
            text: [dgettext("examples", "Many"), dgettext("examples", "Few")]
          },
          series: [
            %{
              name: dgettext("examples", "Orders"),
              type: "heatmap",
              coordinateSystem: "calendar",
              itemStyle: %{borderRadius: 3},
              data: Enum.map(dates, &[Date.to_iso8601(&1), orders[&1]])
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-5xl p-6">
      <.card>
        <.card_header>
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
        </.card_header>
        <.card_content>
          <p class="mb-2 text-xs text-muted-foreground lg:hidden">
            {dgettext("examples", "The year is wider than the screen: scroll sideways.")}
          </p>
          <div
            tabindex="0"
            role="region"
            aria-label={dgettext("examples", "A year of orders, scrolls sideways")}
            class="overflow-x-auto"
          >
            <div class="mx-auto min-w-3xl">
              <.chart
                id={"#{@id}-chart"}
                class="h-44"
                label={description()}
                headers={@headers}
                rows={@rows}
                options={@options}
              />
            </div>
          </div>
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Quiet in January, busy in December, closed on Sundays.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
