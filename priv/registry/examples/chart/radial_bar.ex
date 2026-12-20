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
          legend: %{bottom: 0},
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
            inverse: true,
            axisLabel: %{show: false},
            axisLine: %{show: false}
          },
          polar: %{radius: ["20%", "75%"], center: ["50%", "43%"]},
          # One series for each ring, so the legend names the colours.
          series:
            names
            |> Enum.zip(values)
            |> Enum.with_index()
            |> Enum.map(fn {{name, value}, i} ->
              %{
                name: name,
                type: "bar",
                stack: "ring",
                coordinateSystem: "polar",
                roundCap: true,
                barWidth: 12,
                data: List.replace_at(List.duplicate(nil, length(names)), i, value),
                showBackground: i == 0,
                backgroundStyle: %{color: "var(--muted)"}
              }
            end)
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
