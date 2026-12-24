defmodule MojaUI.Examples.Chart.BarInteractive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar with a choice of numbers")
  def description, do: dgettext("examples", "Calls day by day, April to June")

  @impl true
  def mount(socket), do: {:ok, assign(socket, shown: :answered)}

  @impl true
  def handle_event("show", %{"what" => "answered"}, socket),
    do: {:noreply, assign(socket, shown: :answered)}

  def handle_event("show", %{"what" => "missed"}, socket),
    do: {:noreply, assign(socket, shown: :missed)}

  @impl true
  def render(assigns) do
    days = days()
    values = Enum.map(days, & &1[assigns.shown])

    choices =
      for {key, name} <- [
            answered: dgettext("examples", "Answered"),
            missed: dgettext("examples", "Missed")
          ] do
        %{key: key, name: name, total: days |> Enum.map(& &1[key]) |> Enum.sum()}
      end

    name = Enum.find(choices, &(&1.key == assigns.shown)).name

    assigns =
      assign(assigns,
        choices: choices,
        headers: [dgettext("examples", "Day"), name],
        rows: Enum.map(days, &[day(&1.date), &1[assigns.shown]]),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 24, top: 12, bottom: 0},
          xAxis: %{
            type: "category",
            data: Enum.map(days, &day(&1.date)),
            axisLine: %{show: false},
            axisLabel: %{hideOverlap: true}
          },
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: name,
              type: "bar",
              data: values,
              color: if(assigns.shown == :missed, do: "var(--chart-2)", else: "var(--chart-1)"),
              itemStyle: %{borderRadius: [2, 2, 0, 0]}
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full p-6">
      <.card class="gap-0 overflow-hidden py-0">
        <div class="flex flex-col border-b sm:flex-row">
          <.card_header class="flex-1 content-center py-5">
            <.card_title>{title()}</.card_title>
            <.card_description>{description()}</.card_description>
          </.card_header>
          <div role="group" aria-label={dgettext("examples", "What to show")} class="flex">
            <button
              :for={choice <- @choices}
              type="button"
              aria-pressed={to_string(choice.key == @shown)}
              phx-click="show"
              phx-value-what={choice.key}
              phx-target={@myself}
              class="flex flex-1 flex-col gap-1 border-t px-6 py-4 text-start outline-none not-first:border-s hover:bg-muted/50 focus-visible:ring-[3px] focus-visible:ring-ring focus-visible:ring-inset aria-pressed:bg-muted sm:border-s sm:border-t-0 sm:px-8"
            >
              <span class="text-xs text-muted-foreground">{choice.name}</span>
              <span class="text-2xl leading-none font-semibold tabular-nums">
                {thousands(choice.total)}
              </span>
            </button>
          </div>
        </div>
        <.card_content class="py-6">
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

  defp thousands(number),
    do: number |> to_string() |> String.replace(~r/\B(?=(\d{3})+\z)/, ",")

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
