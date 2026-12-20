defmodule MojaUI.Examples.Chart.TooltipPercent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Tooltip with percentages")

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
    shares = Enum.map(values, &Float.round(&1 / total * 100, 1))

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Channel"), dgettext("examples", "Share of calls")],
        rows: Enum.zip_with(names, shares, fn name, share -> [name, "#{share}%"] end),
        options: %{
          tooltip: %{trigger: "item", valueKind: "percent"},
          legend: %{bottom: 0},
          series: [
            %{
              type: "pie",
              radius: ["45%", "65%"],
              center: ["50%", "45%"],
              itemStyle: %{borderColor: "var(--background)", borderWidth: 2, borderRadius: 4},
              label: %{show: false},
              data:
                Enum.zip_with(names, shares, fn name, share -> %{name: name, value: share} end)
            }
          ]
        }
      )

    ~H"""
    <div id={@id} class="w-full max-w-3xl p-6">
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Share of calls by channel")}
        headers={@headers}
        rows={@rows}
        options={@options}
      />
    </div>
    """
  end
end
