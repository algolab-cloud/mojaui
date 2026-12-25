defmodule MojaUI.Examples.Chart.RadarLegend do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radar with a legend")
  def description, do: dgettext("examples", "Marks out of 100, June")

  @impl true
  def render(assigns) do
    skills = [
      dgettext("examples", "Greeting"),
      dgettext("examples", "Accuracy"),
      dgettext("examples", "Speed"),
      dgettext("examples", "Tone"),
      dgettext("examples", "Follow-up")
    ]

    assistant = [86, 78, 90, 70, 65]
    staff = [70, 60, 75, 85, 55]

    assigns =
      assign(assigns,
        headers: [
          dgettext("examples", "Skill"),
          dgettext("examples", "Assistant"),
          dgettext("examples", "Staff")
        ],
        rows: Enum.zip_with([skills, assistant, staff], & &1),
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{bottom: 0, itemGap: 8},
          radar: %{
            indicator: Enum.map(skills, &%{name: &1, max: 100}),
            radius: "70%",
            center: ["50%", "47%"]
          },
          series: [
            %{
              type: "radar",
              data: [
                %{
                  name: dgettext("examples", "Assistant"),
                  value: assistant,
                  symbol: "none",
                  areaStyle: %{opacity: 0.2}
                },
                %{
                  name: dgettext("examples", "Staff"),
                  value: staff,
                  symbol: "none",
                  areaStyle: %{opacity: 0.2}
                }
              ]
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
            label={dgettext("examples", "Marks out of 100, June")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The assistant is faster. Staff have the better tone.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
