defmodule MojaUI.Examples.Chart.BarLabelsInside do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar with names inside")
  def description, do: dgettext("examples", "Calls answered, January to June")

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

    answered = [420, 510, 468, 590, 640, 702]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Month"), dgettext("examples", "Answered")],
        rows: Enum.zip_with([months, answered], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 0, right: 40, top: 0, bottom: 0, containLabel: false},
          xAxis: %{type: "value", axisLabel: %{show: false}, splitLine: %{show: false}},
          yAxis: %{type: "category", data: months, inverse: true, show: false},
          legend: %{show: false},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "bar",
              data: answered,
              itemStyle: %{borderRadius: 6},
              barCategoryGap: "20%",
              label: %{show: true, position: "insideLeft", formatter: "{b}", color: "white"}
            },
            # The numbers: a second, empty bar over the first.
            %{
              name: dgettext("examples", "Answered"),
              type: "bar",
              data: answered,
              barGap: "-100%",
              silent: true,
              tooltip: %{show: false},
              itemStyle: %{color: "transparent"},
              label: %{show: true, position: "right", color: "var(--foreground)"}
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
            label={dgettext("examples", "Calls answered, January to June")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "702 calls in June, 10% more than in May.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
