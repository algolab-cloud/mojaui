defmodule MojaUI.Examples.Chart.RadialGauge do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radial progress")
  def description, do: dgettext("examples", "Answer rate, June")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Measure"), dgettext("examples", "Value")],
        rows: [[dgettext("examples", "Answer rate"), "93%"]],
        options: %{
          series: [
            %{
              type: "gauge",
              radius: "85%",
              startAngle: 90,
              endAngle: -270,
              pointer: %{show: false},
              progress: %{
                show: true,
                overlap: false,
                roundCap: true,
                width: 16,
                itemStyle: %{color: "var(--chart-1)"}
              },
              axisLine: %{roundCap: true, lineStyle: %{width: 16, color: [[1, "var(--muted)"]]}},
              axisTick: %{show: false},
              splitLine: %{show: false},
              axisLabel: %{show: false},
              detail: %{
                formatter: "{value}%",
                fontSize: 32,
                fontWeight: 600,
                color: "var(--foreground)",
                offsetCenter: [0, 0]
              },
              data: [%{value: 93}]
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
            class="h-64"
            label={dgettext("examples", "Answer rate, 93 percent")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "52 of 754 calls were missed.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
