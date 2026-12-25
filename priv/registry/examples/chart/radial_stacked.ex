defmodule MojaUI.Examples.Chart.RadialStacked do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Stacked half circle")
  def description, do: dgettext("examples", "Answered calls, by staff and by the assistant")

  @impl true
  def render(assigns) do
    staff = 354
    assistant = 348

    assigns =
      assign(assigns,
        headers: [dgettext("examples", "Answered by"), dgettext("examples", "Calls")],
        rows: [
          [dgettext("examples", "Staff"), staff],
          [dgettext("examples", "Assistant"), assistant]
        ],
        options: %{
          tooltip: %{trigger: "item"},
          legend: %{bottom: 0, itemGap: 8},
          angleAxis: %{
            type: "value",
            max: staff + assistant,
            startAngle: 180,
            endAngle: 0,
            show: false
          },
          radiusAxis: %{type: "category", data: [dgettext("examples", "Jun")], show: false},
          polar: %{radius: ["85%", "125%"], center: ["50%", "72%"]},
          series: [
            %{
              name: dgettext("examples", "Staff"),
              type: "bar",
              stack: "calls",
              coordinateSystem: "polar",
              data: [staff],
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2, borderRadius: 6}
            },
            %{
              name: dgettext("examples", "Assistant"),
              type: "bar",
              stack: "calls",
              coordinateSystem: "polar",
              data: [assistant],
              itemStyle: %{borderColor: "var(--card)", borderWidth: 2, borderRadius: 6}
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
            label={dgettext("examples", "Answered calls, by staff and by the assistant")}
            headers={@headers}
            rows={@rows}
            options={@options}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The assistant took half of the calls in June.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
