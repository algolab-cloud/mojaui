defmodule MojaUI.Examples.Chart.PieStacked do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Pie in two rings")
  def description, do: dgettext("examples", "Calls by channel, May inside and June outside")

  @impl true
  def render(assigns) do
    names = [
      dgettext("examples", "Phone"),
      dgettext("examples", "WhatsApp"),
      dgettext("examples", "Web chat"),
      dgettext("examples", "SMS"),
      dgettext("examples", "Other")
    ]

    may = [330, 190, 120, 88, 60]
    june = [312, 268, 174, 96, 50]

    slices = fn values ->
      Enum.zip_with(names, values, fn name, value -> %{name: name, value: value} end)
    end

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Channel"),
          dgettext("examples", "May"),
          dgettext("examples", "Jun")
        ],
        rows: Enum.zip_with([names, may, june], & &1),
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{show: false},
          series: [
            %{
              name: dgettext("examples", "May"),
              type: "pie",
              radius: "48%",
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2},
              label: %{show: false},
              data: slices.(may)
            },
            %{
              name: dgettext("examples", "Jun"),
              type: "pie",
              radius: ["56%", "85%"],
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2},
              label: %{show: false},
              data: slices.(june)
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
            label={dgettext("examples", "Calls by channel, May inside and June outside")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "WhatsApp grew the most, from 190 to 268.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
