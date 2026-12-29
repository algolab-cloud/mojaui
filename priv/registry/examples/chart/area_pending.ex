defmodule MojaUI.Examples.Chart.AreaPending do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Area with a month that is not over")
  def description, do: dgettext("examples", "Calls answered, August so far")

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

    answered = [420, 510, 468, 590, 640, 702, 731, 690]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Month"), dgettext("examples", "Answered")],
        rows: Enum.zip_with([months, answered], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 16, top: 12, bottom: 6},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Answered"),
              type: "line",
              data: answered,
              pending: 1,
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
            class="h-56"
            fill="gradient"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The dashed part can still change: August is not over.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
