defmodule MojaUI.Examples.Chart.Reveal do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.NativeSelect

  @kinds ~w(start end center edges up sweep)

  def title, do: dgettext("examples", "Entrance")
  def description, do: dgettext("examples", "How the finished drawing comes into view")

  @impl true
  def mount(socket), do: {:ok, assign(socket, reveal: "start", run: 0)}

  # The entrance is played once for each chart, so to see it again is a new chart.
  @impl true
  def handle_event("reveal", %{"reveal" => reveal}, socket) when reveal in @kinds,
    do: {:noreply, assign(socket, reveal: reveal, run: socket.assigns.run + 1)}

  def handle_event("again", _params, socket),
    do: {:noreply, assign(socket, run: socket.assigns.run + 1)}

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
          {dgettext("examples", "From the start side"), "start"},
          {dgettext("examples", "From the end side"), "end"},
          {dgettext("examples", "From the middle"), "center"},
          {dgettext("examples", "From both edges"), "edges"},
          {dgettext("examples", "From below"), "up"},
          {dgettext("examples", "Like a clock hand"), "sweep"}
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
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          series: [
            %{
              name: dgettext("examples", "Staff"),
              type: "line",
              data: staff,
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2},
              areaStyle: %{}
            },
            %{
              name: dgettext("examples", "Assistant"),
              type: "line",
              data: assistant,
              smooth: true,
              symbol: "none",
              lineStyle: %{width: 2},
              areaStyle: %{}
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
          <form
            id={"#{@id}-form"}
            phx-change="reveal"
            phx-submit="again"
            phx-target={@myself}
            class="flex items-center gap-2"
          >
            <.native_select
              id={"#{@id}-kind"}
              name="reveal"
              size="sm"
              aria-label={dgettext("examples", "Entrance")}
              value={@reveal}
              options={@choices}
            />
            <.button id={"#{@id}-again"} type="submit" variant="outline" size="sm">
              {dgettext("examples", "Play again")}
            </.button>
          </form>
          <.chart
            id={"#{@id}-chart-#{@run}"}
            class="h-56"
            label={dgettext("examples", "Answered calls, by staff and by the assistant")}
            headers={@headers}
            rows={@rows}
            options={@options}
            fill="gradient"
            reveal={@reveal}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "No frame of it shows a false number.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
