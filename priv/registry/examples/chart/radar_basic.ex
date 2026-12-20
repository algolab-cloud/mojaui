defmodule MojaUI.Examples.Chart.RadarBasic do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radar")

  @impl true
  def render(assigns) do
    axes = [
      dgettext("examples", "Greeting"),
      dgettext("examples", "Accuracy"),
      dgettext("examples", "Speed"),
      dgettext("examples", "Tone"),
      dgettext("examples", "Follow-up")
    ]

    series = [{dgettext("examples", "Assistant"), [86, 78, 90, 70, 65]}]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Skill") | Enum.map(series, &elem(&1, 0))],
        rows:
          axes
          |> Enum.with_index()
          |> Enum.map(fn {axis, i} ->
            [axis | Enum.map(series, fn {_, v} -> Enum.at(v, i) end)]
          end),
        options: %{
          tooltip: %{trigger: "item"},
          radar: %{
            indicator: Enum.map(axes, &%{name: &1, max: 100}),
            radius: "50%",
            center: ["50%", "50%"]
          },
          series: [
            %{
              type: "radar",
              symbol: "none",
              data:
                Enum.map(series, fn {name, values} ->
                  %{
                    name: name,
                    value: values,
                    areaStyle: %{opacity: 0.15},
                    lineStyle: %{width: 2}
                  }
                end)
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Assistant skills")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
