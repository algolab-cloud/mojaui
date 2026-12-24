defmodule MojaUI.Examples.Chart.BarStacked do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Stacked bar")
  def description, do: dgettext("examples", "Visitors by device, January to June")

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

    desktop = [310, 342, 298, 365, 402, 420]
    mobile = [280, 325, 390, 455, 510, 588]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Desktop"),
          dgettext("examples", "Mobile")
        ],
        rows: Enum.zip_with([months, desktop, mobile], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Desktop"),
              type: "bar",
              data: desktop,
              stack: "total",
              barCategoryGap: "25%",
              itemStyle: %{borderColor: "var(--card)", borderWidth: 1, borderRadius: 4}
            },
            %{
              name: dgettext("examples", "Mobile"),
              type: "bar",
              data: mobile,
              stack: "total",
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
            label={dgettext("examples", "Visitors by device, January to June")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "More visitors come on a mobile phone since March.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
