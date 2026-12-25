defmodule MojaUI.Examples.Chart.TooltipPercent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Tooltip with percentages")
  def description, do: dgettext("examples", "Share of the calls in June, by channel")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "WhatsApp"),
      dgettext("examples", "Web chat"),
      dgettext("examples", "SMS"),
      dgettext("examples", "Other")
    ]

    shares = [34.7, 29.8, 19.3, 10.7, 5.6]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Channel"), dgettext("examples", "Share of calls")],
        rows: Enum.zip_with(names, shares, fn name, share -> [name, "#{share}%"] end),
        options: %{
          tooltip: %{trigger: "item", valueKind: "percent"},
          legend: %{bottom: 0, itemGap: 8},
          series: [
            %{
              name: dgettext("examples", "Share of calls"),
              type: "pie",
              radius: ["48%", "74%"],
              center: ["50%", "42%"],
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2},
              label: %{show: false},
              data:
                Enum.zip_with(names, shares, fn name, share -> %{name: name, value: share} end)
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
            label={dgettext("examples", "Share of the calls in June, by channel")}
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
