defmodule MojaUI.Examples.Chart.Loading do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Card
  import MojaUI.Components.Chart

  def title, do: dgettext("examples", "Loading")
  def description, do: dgettext("examples", "The numbers are on their way")

  @impl true
  def mount(socket), do: {:ok, assign(socket, loading: true)}

  @impl true
  def handle_event("toggle", _params, socket),
    do: {:noreply, assign(socket, loading: !socket.assigns.loading)}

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
        headers: [
          dgettext("examples", "Month"),
          dgettext("examples", "Staff"),
          dgettext("examples", "Assistant")
        ],
        rows: Enum.zip_with([months, staff, assistant], & &1),
        options: %{
          tooltip: %{trigger: "axis"},
          xAxis: %{type: "category", data: months, axisLine: %{show: false}},
          yAxis: %{type: "value", splitNumber: 3, axisLabel: %{show: false}},
          grid: %{left: 16, right: 16, top: 12, bottom: 32},
          legend: %{bottom: 0},
          series: [
            %{
              name: dgettext("examples", "Staff"),
              type: "bar",
              data: staff,
              barGap: "12%",
              itemStyle: %{borderRadius: [6, 6, 0, 0]}
            },
            %{
              name: dgettext("examples", "Assistant"),
              type: "bar",
              data: assistant,
              barGap: "12%",
              itemStyle: %{borderRadius: [6, 6, 0, 0]}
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
          <.button
            id={"#{@id}-toggle"}
            variant="outline"
            size="sm"
            class="self-start"
            phx-click="toggle"
            phx-target={@myself}
          >
            {if @loading,
              do: dgettext("examples", "Show the numbers"),
              else: dgettext("examples", "Wait again")}
          </.button>
          <.chart
            id={"#{@id}-chart"}
            class="h-56"
            label={dgettext("examples", "Answered calls, by staff and by the assistant")}
            headers={@headers}
            rows={@rows}
            options={@options}
            loading={@loading}
            reveal="up"
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "The box keeps its height, so nothing on the page moves.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
