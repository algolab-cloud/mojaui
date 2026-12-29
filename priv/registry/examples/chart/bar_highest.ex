defmodule MojaUI.Examples.Chart.BarHighest do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar with the best day lit")
  def description, do: dgettext("examples", "Orders last week")

  @impl true
  def render(assigns) do
    days = [
      dgettext("examples", "Mon"),
      dgettext("examples", "Tue"),
      dgettext("examples", "Wed"),
      dgettext("examples", "Thu"),
      dgettext("examples", "Fri"),
      dgettext("examples", "Sat"),
      dgettext("examples", "Sun")
    ]

    orders = [42, 38, 51, 47, 73, 64, 29]
    best = Enum.max(orders)

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Day"), dgettext("examples", "Orders")],
        rows: Enum.zip_with([days, orders], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 28, bottom: 6},
          xAxis: %{
            type: "category",
            data: days,
            axisLabel: %{interval: 0, fontSize: 11},
            axisLine: %{show: false}
          },
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Orders"),
              type: "bar",
              barCategoryGap: "28%",
              itemStyle: %{borderRadius: [6, 6, 0, 0]},
              # Only the highest bar is solid, and only it has a number.
              data:
                Enum.map(orders, fn
                  ^best ->
                    %{
                      value: best,
                      fill: "solid",
                      label: %{
                        show: true,
                        position: "top",
                        color: "var(--foreground)",
                        fontWeight: 600
                      }
                    }

                  value ->
                    value
                end)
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
            fill="outline"
            label={description()}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Friday brought 73 orders, more than any other day.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
