defmodule MojaUI.Examples.Chart.TooltipFormatted do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Tooltip with short numbers")
  def description, do: dgettext("examples", "Visitors by device, in thousands")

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

    desktop = [1860, 2050, 1790, 2190, 2410, 2520]
    mobile = [1680, 1950, 2340, 2730, 3060, 3530]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Desktop"),
          dgettext("examples", "Mobile")
        ],
        rows: Enum.zip_with([months, desktop, mobile], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}, valueKind: "compact"},
          grid: %{left: 12, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", axisLabel: %{formatterKind: "compact"}},
          series: [
            %{
              name: dgettext("examples", "Desktop"),
              type: "bar",
              data: desktop,
              stack: "calls",
              barCategoryGap: "25%",
              itemStyle: %{borderColor: "var(--card)", borderWidth: 1, borderRadius: 4}
            },
            %{
              name: dgettext("examples", "Mobile"),
              type: "bar",
              data: mobile,
              stack: "calls",
              barCategoryGap: "25%",
              itemStyle: %{borderColor: "var(--card)", borderWidth: 1, borderRadius: 4}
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
            label={dgettext("examples", "Visitors by device, in thousands")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "2.5K is short for 2,520.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
