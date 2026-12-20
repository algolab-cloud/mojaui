defmodule MojaUI.Examples.Chart.PieRose do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Pie as a rose")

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
    total = Enum.sum(values)

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Channel"),
          dgettext("examples", "Calls"),
          dgettext("examples", "Share of calls")
        ],
        rows:
          Enum.zip(names, values)
          |> Enum.map(fn {name, value} -> [name, value, "#{round(value / total * 100)}%"] end),
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{bottom: 0},
          series: [
            %{
              type: "pie",
              radius: ["15%", "65%"],
              center: ["50%", "45%"],
              roseType: "area",
              itemStyle: %{borderColor: "var(--background)", borderWidth: 2, borderRadius: 4},
              label: %{show: false},
              data:
                Enum.zip_with(names, values, fn name, value -> %{name: name, value: value} end)
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Calls by channel, rose")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
