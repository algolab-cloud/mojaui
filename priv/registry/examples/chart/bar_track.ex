defmodule MojaUI.Examples.Chart.BarTrack do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Bar on a track")
  def description, do: dgettext("examples", "Hours covered, out of 24")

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

    hours = [18, 20, 19, 22, 24, 14, 10]

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Day"), dgettext("examples", "Hours")],
        rows: Enum.zip_with([days, hours], & &1),
        options: %{
          tooltip: %{trigger: "axis", axisPointer: %{type: "shadow"}},
          grid: %{left: 16, right: 16, top: 12, bottom: 0},
          xAxis: %{type: "category", data: days, axisLine: %{show: false}},
          yAxis: %{type: "value", max: 24, axisLabel: %{show: false}, splitLine: %{show: false}},
          series: [
            %{
              name: dgettext("examples", "Hours"),
              type: "bar",
              data: hours,
              barWidth: 16,
              itemStyle: %{borderRadius: 8},
              showBackground: true,
              backgroundStyle: %{color: "var(--muted)", borderRadius: 8}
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
            label={dgettext("examples", "Hours covered, out of 24")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Only Friday is covered day and night.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
