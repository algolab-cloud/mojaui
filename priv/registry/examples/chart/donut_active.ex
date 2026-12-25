defmodule MojaUI.Examples.Chart.DonutActive do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Donut with one picked out")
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
              radius: ["50%", "78%"],
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2},
              selectedMode: "single",
              selectedOffset: 10,
              label: %{show: false},
              data:
                names
                |> Enum.zip(values)
                |> Enum.map(fn {name, value} ->
                  %{name: name, value: value, selected: value == Enum.max(values)}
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
