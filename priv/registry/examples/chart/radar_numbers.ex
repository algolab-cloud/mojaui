defmodule MojaUI.Examples.Chart.RadarNumbers do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radar with numbers")
  def description, do: dgettext("examples", "Marks for the assistant, June")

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

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Skill"), dgettext("examples", "Assistant")],
        rows: Enum.zip_with([skills, assistant], & &1),
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{show: false},
          radar: %{
            indicator:
              Enum.zip_with(skills, assistant, fn skill, mark ->
                %{name: "#{skill}\n#{mark}", max: 100}
              end),
            radius: "66%",
            axisName: %{color: "var(--foreground)", lineHeight: 16}
          },
          series: [
            %{
              type: "radar",
              data: [
                %{
                  name: dgettext("examples", "Assistant"),
                  value: assistant,
                  symbol: "none",
                  areaStyle: %{opacity: 0.35}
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
            label={dgettext("examples", "Marks for the assistant, June")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Best at speed, weakest at follow-up.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
