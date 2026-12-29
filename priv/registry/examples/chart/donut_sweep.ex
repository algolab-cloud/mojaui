defmodule MojaUI.Examples.Chart.DonutSweep do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Donut that sweeps in")
  def description, do: dgettext("examples", "900 calls in June, by channel")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "Chat"),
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
          tooltip: %{trigger: "item"},
          legend: %{bottom: 0, itemGap: 8},
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "pie",
              radius: ["52%", "74%"],
              center: ["50%", "42%"],
              padAngle: 4,
              itemStyle: %{borderRadius: 10},
              label: %{show: false},
              data:
                Enum.zip_with(names, values, fn name, value -> %{name: name, value: value} end)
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
            fill="gradient"
            reveal="sweep"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "It comes into view like a clock hand, once.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
