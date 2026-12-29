defmodule MojaUI.Examples.Chart.ComposedAverage do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bars with their average")
  def description, do: dgettext("examples", "Calls answered, and the average of three months")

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

    answered = [420, 510, 468, 590, 640, 702, 655, 760]
    average = [nil, nil, 466, 523, 566, 644, 666, 706]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Answered"),
          dgettext("examples", "Average")
        ],
        rows: Enum.zip_with([months, answered, average], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "bar",
              data: answered,
              fill: "gradient",
              barCategoryGap: "30%",
              itemStyle: %{borderRadius: [6, 6, 0, 0]}
            },
            %{
              name: dgettext("examples", "Average"),
              type: "line",
              data: average,
              smooth: true,
              dots: "ring",
              lineStyle: %{width: 2.5}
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
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The average evens out good and bad months: the calls grow steadily.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
