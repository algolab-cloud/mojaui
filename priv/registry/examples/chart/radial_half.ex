defmodule MojaUI.Examples.Chart.RadialHalf do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radial half dial")
  def description, do: dgettext("examples", "Orders sent on time, June")

  @impl true
  def render(assigns) do
    value = 87

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Measure"), dgettext("examples", "Value")],
        rows: [[dgettext("examples", "Sent on time"), "87%"]],
        options: %{
          series: [
            %{
              type: "gauge",
              radius: "138%",
              center: ["50%", "88%"],
              startAngle: 180,
              endAngle: 0,
              pointer: %{show: false},
              progress: %{
                show: true,
                overlap: false,
                roundCap: true,
                width: 18,
                itemStyle: %{
                  color: %{
                    type: "linear",
                    x: 0,
                    y: 0,
                    x2: 1,
                    y2: 0,
                    colorStops: [
                      %{offset: 0, color: "var(--chart-3)"},
                      %{offset: 1, color: "var(--chart-1)"}
                    ]
                  }
                }
              },
              axisLine: %{roundCap: true, lineStyle: %{width: 18, color: [[1, "var(--muted)"]]}},
              axisTick: %{show: false},
              splitLine: %{show: false},
              axisLabel: %{show: false},
              detail: %{
                formatter: "{value}%",
                fontSize: 34,
                fontWeight: 600,
                color: "var(--foreground)",
                offsetCenter: [0, "-18%"]
              },
              title: %{offsetCenter: [0, "4%"], color: "var(--muted-foreground)", fontSize: 13},
              data: [%{value: value, name: dgettext("examples", "sent on time")}]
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
            class="h-52"
            reveal="start"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Up from 81% in May.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
