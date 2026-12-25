defmodule MojaUI.Examples.Chart.LineDotColors do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Line with dots in many colours")
  def description, do: dgettext("examples", "900 calls in June, by channel")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "WhatsApp"),
      dgettext("examples", "Web chat"),
      dgettext("examples", "SMS"),
      dgettext("examples", "Other")
    ]

    values = [312, 268, 174, 96, 50]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Channel"), dgettext("examples", "Calls")],
        rows: Enum.zip_with([names, values], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          grid: %{left: 16, right: 16, top: 12, bottom: 0},
          xAxis: %{
            type: "category",
            data: names,
            axisLine: %{show: false},
            axisLabel: %{interval: 0, fontSize: 10}
          },
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "line",
              data:
                Enum.with_index(values, fn value, i ->
                  %{value: value, itemStyle: %{color: "var(--chart-#{i + 1})"}}
                end),
              smooth: true,
              symbol: "circle",
              symbolSize: 12,
              lineStyle: %{width: 2, color: "var(--muted-foreground)"}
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
            label={dgettext("examples", "900 calls in June, by channel")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The phone brings 35% of the calls.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
