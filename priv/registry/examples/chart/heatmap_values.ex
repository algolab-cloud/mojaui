defmodule MojaUI.Examples.Chart.HeatmapValues do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Heatmap with the numbers")
  def description, do: dgettext("examples", "Orders by shop and month")

  @impl true
  def render(assigns) do
    months = [
      dgettext("examples", "Jan"),
      dgettext("examples", "Feb"),
      dgettext("examples", "Mar"),
      dgettext("examples", "Apr"),
      dgettext("examples", "May"),
      dgettext("examples", "Jun")
    ]

    shops = [
      dgettext("examples", "North"),
      dgettext("examples", "South"),
      dgettext("examples", "East"),
      dgettext("examples", "West")
    ]

    orders = [
      [42, 51, 47, 63, 70, 78],
      [31, 28, 35, 33, 41, 38],
      [58, 62, 66, 71, 69, 84],
      [19, 24, 22, 30, 36, 45]
    ]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Shop") | months],
        rows: Enum.zip_with(shops, orders, &[&1 | &2]),
        options: %{
          tooltip: %{trigger: "item"},
          grid: %{left: 8, right: 0, top: 8, bottom: 6},
          xAxis: %{
            type: "category",
            data: months,
            axisLine: %{show: false},
            splitLine: %{show: false}
          },
          yAxis: %{
            type: "category",
            data: shops,
            inverse: true,
            axisLine: %{show: false},
            splitLine: %{show: false}
          },
          visualMap: %{show: false},
          series: [
            %{
              name: dgettext("examples", "Orders"),
              type: "heatmap",
              itemStyle: %{borderRadius: 6},
              label: %{show: true, fontWeight: 500},
              # White on the full colour, the text colour on the light one.
              data:
                for(
                  {shop, row} <- Enum.zip(shops, orders),
                  {month, value} <- Enum.zip(months, row),
                  do: %{
                    value: [month, shop, value],
                    label: %{color: if(value > 64, do: "white", else: "var(--foreground)")}
                  }
                )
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
            class="h-60"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "East sells the most, and West has more than doubled.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
