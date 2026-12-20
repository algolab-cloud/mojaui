defmodule MojaUI.Examples.Chart.RadialBar do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radial bar")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "WhatsApp"),
      dgettext("examples", "Web chat"),
      dgettext("examples", "SMS"),
      dgettext("examples", "Other")
    ]

    values = [275, 200, 187, 173, 90]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Channel"), dgettext("examples", "Calls")],
        rows: Enum.zip_with(names, values, fn name, value -> [name, value] end),
        options: %{
          tooltip: %{trigger: "item"},
          angleAxis: %{
            type: "value",
            max: 300,
            axisLabel: %{show: false},
            splitLine: %{show: false},
            axisLine: %{show: false}
          },
          radiusAxis: %{
            type: "category",
            data: names,
            axisLabel: %{show: false},
            axisLine: %{show: false}
          },
          polar: %{radius: ["20%", "80%"], center: ["50%", "50%"]},
          series: [
            %{
              type: "bar",
              coordinateSystem: "polar",
              roundCap: true,
              barWidth: 14,
              data:
                values
                |> Enum.with_index()
                |> Enum.map(fn {value, i} ->
                  %{
                    value: value,
                    name: Enum.at(names, i),
                    itemStyle: %{color: "var(--chart-#{i + 1})"}
                  }
                end),
              backgroundStyle: %{color: "var(--muted)"},
              showBackground: true
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Calls by channel, radial")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
