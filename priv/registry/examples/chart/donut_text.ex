defmodule MojaUI.Examples.Chart.DonutText do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Donut with a total")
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
          series: [
            %{
              name: dgettext("examples", "Calls"),
              type: "pie",
              radius: ["58%", "85%"],
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2},
              label: %{
                show: false,
                position: "center",
                formatter: "{total|900}\n{unit|#{dgettext("examples", "Calls")}}",
                rich: %{
                  total: %{
                    fontSize: 30,
                    fontWeight: 700,
                    lineHeight: 36,
                    color: "var(--foreground)"
                  },
                  unit: %{fontSize: 12, color: "var(--muted-foreground)"}
                }
              },
              # Each slice has this label, so only the first one shows it.
              data:
                names
                |> Enum.zip(values)
                |> Enum.with_index(fn {name, value}, i ->
                  %{name: name, value: value, label: %{show: i == 0}}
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
