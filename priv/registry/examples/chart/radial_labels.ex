defmodule MojaUI.Examples.Chart.RadialLabels do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radial bar with labels")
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
          tooltip: %{trigger: "item"},
          legend: %{show: false},
          angleAxis: %{
            type: "value",
            max: 360,
            axisLabel: %{show: false},
            splitLine: %{show: false},
            axisLine: %{show: false}
          },
          radiusAxis: %{
            type: "category",
            data: names,
            inverse: true,
            axisLabel: %{show: false},
            axisLine: %{show: false},
            splitLine: %{show: false}
          },
          polar: %{radius: ["22%", "92%"]},
          # One series for each ring, so the legend names the colours.
          series:
            names
            |> Enum.zip(values)
            |> Enum.with_index(fn {name, value}, i ->
              %{
                name: name,
                type: "bar",
                stack: "ring",
                coordinateSystem: "polar",
                roundCap: false,
                barWidth: 18,
                data: List.replace_at(List.duplicate(nil, length(names)), i, value),
                showBackground: i == 0,
                backgroundStyle: %{color: "var(--muted)"},
                label: %{
                  show: true,
                  position: "start",
                  formatter: "{a}",
                  color: "var(--foreground)"
                }
              }
            end)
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
