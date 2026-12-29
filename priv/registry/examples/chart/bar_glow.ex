defmodule MojaUI.Examples.Chart.BarGlow do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar with a glow")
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
          grid: %{left: 16, right: 16, top: 12, bottom: 6},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "bar",
              data: answered,
              barCategoryGap: "30%",
              itemStyle: %{borderRadius: [6, 6, 0, 0]}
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
            fill="gradient"
            glow
            label={description()}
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
