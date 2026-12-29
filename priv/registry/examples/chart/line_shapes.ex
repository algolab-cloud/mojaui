defmodule MojaUI.Examples.Chart.LineShapes do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Line with a shape for each series")
  def description, do: dgettext("examples", "Calls by channel, January to June")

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

    series = [
      {dgettext("examples", "Phone"), "dot", [312, 330, 298, 340, 352, 361]},
      {dgettext("examples", "Chat"), "ring", [180, 205, 214, 236, 251, 268]},
      {dgettext("examples", "Web chat"), "square", [96, 118, 125, 140, 161, 174]},
      {dgettext("examples", "SMS"), "diamond", [58, 52, 60, 49, 44, 40]}
    ]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Month") | Enum.map(series, &elem(&1, 0))],
        rows: Enum.zip_with([months | Enum.map(series, &elem(&1, 2))], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 20, right: 20, top: 12, bottom: 52},
          legend: %{bottom: 0, icon: nil, itemWidth: 18, itemGap: 12},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series:
            Enum.map(series, fn {name, dots, calls} ->
              %{
                name: name,
                type: "line",
                data: calls,
                dots: dots,
                symbolSize: 8,
                lineStyle: %{width: 2}
              }
            end)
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
            class="h-64"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext(
            "examples",
            "A dot, a ring, a square or a diamond: nobody has to tell four colours apart."
          )}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
