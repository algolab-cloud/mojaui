defmodule MojaUI.Examples.Chart.Legend do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Card
  import MojaUI.Components.Chart
  import MojaUI.Components.Label
  import MojaUI.Components.NativeSelect

  @places ~w(bottom top start end none)
  @shapes ~w(dot square bar ring)

  def title, do: dgettext("examples", "Legend")
  def description, do: dgettext("examples", "Where it is, and the mark before each name")

  @impl true
  def mount(socket), do: {:ok, assign(socket, place: "top", shape: "bar")}

  @impl true
  def handle_event("legend", %{"place" => place, "shape" => shape}, socket)
      when place in @places and shape in @shapes,
      do: {:noreply, assign(socket, place: place, shape: shape)}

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
        places: [
          {dgettext("examples", "Below"), "bottom"},
          {dgettext("examples", "Above"), "top"},
          {dgettext("examples", "At the start"), "start"},
          {dgettext("examples", "At the end"), "end"},
          {dgettext("examples", "None"), "none"}
        ],
        shapes: [
          {dgettext("examples", "Dot"), "dot"},
          {dgettext("examples", "Square"), "square"},
          {dgettext("examples", "Bar"), "bar"},
          {dgettext("examples", "Ring"), "ring"}
        ],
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
          <form
            id={"#{@id}-form"}
            phx-change="legend"
            phx-target={@myself}
            class="grid grid-cols-2 gap-4"
          >
            <div class="grid gap-1.5">
              <.label for={"#{@id}-place"} class="text-xs">{dgettext("examples", "Place")}</.label>
              <.native_select
                id={"#{@id}-place"}
                name="place"
                size="sm"
                value={@place}
                options={@places}
                wrapper_class="w-full"
              />
            </div>
            <div class="grid gap-1.5">
              <.label for={"#{@id}-shape"} class="text-xs">{dgettext("examples", "Mark")}</.label>
              <.native_select
                id={"#{@id}-shape"}
                name="shape"
                size="sm"
                value={@shape}
                options={@shapes}
                wrapper_class="w-full"
              />
            </div>
          </form>
          <.chart
            id={"#{@id}-chart"}
            class="h-56"
            label={dgettext("examples", "Answered calls, by staff and by the assistant")}
            headers={@headers}
            rows={@rows}
            options={@options}
            legend={@place}
            legend_shape={@shape}
          />
        </.card_content>
        <.card_footer class="text-sm">
          {dgettext("examples", "A press on a name hides its series.")}
        </.card_footer>
      </.card>
    </div>
    """
  end
end
