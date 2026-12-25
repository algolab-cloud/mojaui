defmodule MojaUI.Examples.Chart.AreaInteractive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.NativeSelect

  @ranges %{"90" => 91, "30" => 30, "7" => 7}

  def title, do: dgettext("examples", "Area with a choice of time")
  def description, do: dgettext("examples", "Answered and missed calls, day by day")

  @impl true
  def mount(socket), do: {:ok, assign(socket, range: "90")}

  @impl true
  def handle_event("range", %{"range" => range}, socket) when is_map_key(@ranges, range),
    do: {:noreply, assign(socket, range: range)}

  @impl true
  def render(assigns) do
    days = Enum.take(days(), -@ranges[assigns.range])

    assigns =
      assign(assigns,
        ranges: [
          {dgettext("examples", "Last 3 months"), "90"},
          {dgettext("examples", "Last 30 days"), "30"},
          {dgettext("examples", "Last 7 days"), "7"}
        ],
        headers: [
          dgettext("examples", "Day"),
          dgettext("examples", "Answered"),
          dgettext("examples", "Missed")
        ],
        rows: Enum.map(days, &[day(&1.date), &1.answered, &1.missed]),
        options: %{
          tooltip: %{trigger: "axis"},
          legend: %{bottom: 0},
          grid: %{left: 16, right: 24, top: 12, bottom: 32},
          xAxis: %{
            type: "category",
            data: Enum.map(days, &day(&1.date)),
            boundaryGap: false,
            axisLine: %{show: false},
            axisLabel: %{hideOverlap: true}
          },
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "line",
              smooth: true,
              symbol: "none",
              data: Enum.map(days, & &1.answered),
              areaStyle: gradient("var(--chart-1)")
            },
            %{
              name: dgettext("examples", "Missed"),
              type: "line",
              smooth: true,
              symbol: "none",
              data: Enum.map(days, & &1.missed),
              areaStyle: gradient("var(--chart-2)")
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full p-6">
      <.card>
        <.card_header class="border-b max-sm:has-data-[slot=card-action]:grid-cols-1">
          <.card_title>{title()}</.card_title>
          <.card_description>{description()}</.card_description>
          <.card_action class="max-sm:col-start-1 max-sm:row-start-3 max-sm:mt-2 max-sm:justify-self-start">
            <form id={"#{@id}-form"} phx-change="range" phx-target={@myself}>
              <.native_select
                id={"#{@id}-range"}
                name="range"
                aria-label={dgettext("examples", "Period")}
                value={@range}
                options={@ranges}
              />
            </form>
          </.card_action>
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
      </.card>
    </div>
    """
  end

  defp gradient(color) do
    %{
      opacity: 0.5,
      color: %{
        type: "linear",
        x: 0,
        y: 0,
        x2: 0,
        y2: 1,
        colorStops: [%{offset: 0, color: color}, %{offset: 1, color: "var(--card)"}]
      }
    }
  end

  # Made-up numbers: fewer calls at the weekend, and slow growth.
  defp days do
    for {date, i} <- Enum.with_index(Date.range(~D[2026-04-01], ~D[2026-06-30])) do
      weekend = if Date.day_of_week(date) > 5, do: 0.55, else: 1

      %{
        date: date,
        answered: round((60 + rem(i * i * 7 + i * 13, 43) + i * 0.6) * weekend),
        missed: round((34 + rem(i * i * 5 + i * 11, 29) - i * 0.2) * weekend)
      }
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
