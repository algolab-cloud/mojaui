defmodule MojaUI.Examples.Chart.LineHighlight do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Line that steps forward")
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
      {dgettext("examples", "Phone"), [312, 330, 298, 340, 352, 361]},
      {dgettext("examples", "Chat"), [180, 205, 214, 236, 251, 268]},
      {dgettext("examples", "Web chat"), [96, 118, 125, 140, 161, 174]},
      {dgettext("examples", "SMS"), [58, 52, 60, 49, 44, 40]}
    ]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Month") | Enum.map(series, &elem(&1, 0))],
        rows: Enum.zip_with([months | Enum.map(series, &elem(&1, 1))], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 16, top: 12, bottom: 52},
          legend: %{bottom: 0, itemGap: 12},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series:
            Enum.map(series, fn {name, calls} ->
              %{
                name: name,
                type: "line",
                data: calls,
                smooth: true,
                symbol: "none",
                lineStyle: %{width: 2.5},
                triggerLineEvent: true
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
            highlight
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Point at a line or at its name: the others step back.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
