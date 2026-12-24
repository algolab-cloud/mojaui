defmodule MojaUI.Examples.Chart.BarNegative do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar below zero")
  def description, do: dgettext("examples", "Change in the number of customers")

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

    change = [38, 52, -21, 44, -35, 61]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Month"), dgettext("examples", "Net change")],
        rows: Enum.zip_with([months, change], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 20, bottom: 20},
          xAxis: %{type: "category", data: months, show: false},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Net change"),
              type: "bar",
              data:
                Enum.map(change, fn value ->
                  %{
                    value: value,
                    itemStyle: %{
                      color: if(value < 0, do: "var(--chart-2)", else: "var(--chart-1)")
                    },
                    label: %{position: if(value < 0, do: "bottom", else: "top")}
                  }
                end),
              itemStyle: %{borderRadius: 4},
              barCategoryGap: "20%",
              label: %{show: true, formatter: "{b}", color: "var(--foreground)"}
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
            label={dgettext("examples", "Change in the number of customers")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "139 more customers than in December.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
