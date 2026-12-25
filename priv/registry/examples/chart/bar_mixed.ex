defmodule MojaUI.Examples.Chart.BarMixed do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar in many colours")
  def description, do: dgettext("examples", "900 calls in June, by channel")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "WhatsApp"),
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
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 24, right: 16, top: 0, bottom: 0},
          xAxis: %{type: "value", axisLabel: %{show: false}, splitLine: %{show: false}},
          yAxis: %{type: "category", data: names, inverse: true, axisLine: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "bar",
              data:
                Enum.with_index(values, fn value, i ->
                  %{value: value, itemStyle: %{color: "var(--chart-#{i + 1})"}}
                end),
              itemStyle: %{borderRadius: 6},
              barCategoryGap: "20%"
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
            label={dgettext("examples", "900 calls in June, by channel")}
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
