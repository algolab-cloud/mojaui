defmodule MojaUI.Examples.Chart.Live do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Chart
  import MojaUI.Components.Button

  def title, do: dgettext("examples", "Updated by the server")

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, values: [8, 14, 11, 19, 16])}

  @impl true
  def update(assigns, socket), do: {:ok, assign(socket, assigns)}

  @impl true
  def handle_event("more", _params, socket) do
    values =
      Enum.take(socket.assigns.values ++ [rem(length(socket.assigns.values) * 7, 13) + 10], -8)

    {:noreply, assign(socket, :values, values)}
  end

  @impl true
  def render(assigns) do
    assigns = assign(assigns, :days, Enum.to_list(1..length(assigns.values)))

    ~H"""
    <div id={@id} class="flex w-full max-w-2xl flex-col gap-4 p-6">
      <.button
        id={"#{@id}-more"}
        variant="outline"
        size="sm"
        phx-click="more"
        phx-target={@myself}
        class="self-start"
      >
        {dgettext("examples", "Add a reading")}
      </.button>
      <.chart
        id={"#{@id}-chart"}
        label={dgettext("examples", "Readings")}
        headers={[dgettext("examples", "Reading"), dgettext("examples", "Value")]}
        rows={Enum.zip_with(@days, @values, fn d, v -> [d, v] end)}
        options={
          %{
            tooltip: %{trigger: "axis"},
            xAxis: %{type: "category", boundaryGap: false, data: @days},
            yAxis: %{type: "value"},
            series: [
              %{
                name: dgettext("examples", "Value"),
                type: "line",
                data: @values,
                smooth: true,
                areaStyle: %{opacity: 0.12}
              }
            ]
          }
        }
      />
    </div>
    """
  end
end
