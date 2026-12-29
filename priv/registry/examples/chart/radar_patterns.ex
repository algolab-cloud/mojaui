defmodule MojaUI.Examples.Chart.RadarPatterns do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Radar with patterns")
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

    assistant = [86, 78, 92, 60, 65]
    staff = [74, 88, 55, 93, 80]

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
          legend: %{bottom: 0},
          radar: %{
            indicator: Enum.map(skills, &%{name: &1, max: 100}),
            radius: "58%",
            center: ["50%", "46%"]
          },
          # One series for each shape, so each has a fill of its own.
          series: [
            %{
              type: "radar",
              fill: "hatched",
              data: [
                %{
                  name: dgettext("examples", "Assistant"),
                  value: assistant,
                  itemStyle: %{color: "var(--chart-1)"}
                }
              ]
            },
            %{
              type: "radar",
              fill: "dots",
              data: [
                %{
                  name: dgettext("examples", "Staff"),
                  value: staff,
                  itemStyle: %{color: "var(--chart-2)"}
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
            class="h-72"
            dots="none"
            label={description()}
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
