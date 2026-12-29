defmodule MojaUI.Examples.Chart.Background do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.Segmented

  def title, do: dgettext("examples", "Background")
  def description, do: dgettext("examples", "A faint pattern behind the drawing")

  @impl true
  def mount(socket), do: {:ok, assign(socket, background: "dots")}

  @impl true
  def handle_event("background", %{"value" => value}, socket)
      when value in ~w(dots grid lines checks),
      do: {:noreply, assign(socket, background: value)}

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

    staff = [290, 345, 258, 350, 335, 354]
    assistant = [130, 165, 210, 240, 305, 348]

    assigns =
      assign(assigns,
        choices: [
          %{value: "dots", label: dgettext("examples", "Dots")},
          %{value: "grid", label: dgettext("examples", "Grid")},
          %{value: "lines", label: dgettext("examples", "Lines")},
          %{value: "checks", label: dgettext("examples", "Checks")}
        ],
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Staff"),
          dgettext("examples", "Assistant")
        ],
        rows: Enum.zip_with([months, staff, assistant], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          xAxis: %{type: "category", data: months, boundaryGap: false, axisLine: %{show: false}},
          yAxis: %{
            type: "value",
            splitNumber: 3,
            splitLine: %{show: false},
            axisLabel: %{show: false}
          },
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          series: [
            %{
              name: dgettext("examples", "Staff"),
              type: "line",
              data: staff,
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2}
            },
            %{
              name: dgettext("examples", "Assistant"),
              type: "line",
              data: assistant,
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2}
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
        <.card_content class="flex flex-col gap-4">
          <.segmented_tabs
            id={"#{@id}-choice"}
            label={dgettext("examples", "Background")}
            items={@choices}
            value={@background}
            on_change="background"
            target={@myself}
            class="self-start"
          />
          <.chart
            id={"#{@id}-chart"}
            class="h-56"
            label={dgettext("examples", "Answered calls, by staff and by the assistant")}
            headers={@headers}
            rows={@rows}
            options={@options}
            background={@background}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "Without grid lines the pattern has the room to itself.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
