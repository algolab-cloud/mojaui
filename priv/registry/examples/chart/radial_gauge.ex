defmodule MojaUI.Examples.Chart.RadialGauge do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radial progress")

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Measure"), dgettext("examples", "Value")],
        rows: [[dgettext("examples", "Answer rate"), "72%"]],
        options: %{
          series: [
            %{
              type: "gauge",
              startAngle: 90,
              endAngle: -270,
              pointer: %{show: false},
              progress: %{
                show: true,
                overlap: false,
                roundCap: true,
                width: 16,
                itemStyle: %{color: "var(--chart-2)"}
              },
              axisLine: %{roundCap: true, lineStyle: %{width: 16, color: [[1, "var(--muted)"]]}},
              axisTick: %{show: false},
              splitLine: %{show: false},
              axisLabel: %{show: false},
              detail: %{
                valueAnimation: true,
                formatter: "{value}%",
                fontSize: 32,
                fontWeight: 600,
                color: "var(--foreground)",
                offsetCenter: [0, 0]
              },
              data: [%{value: 72}]
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Answer rate, 72 percent")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
