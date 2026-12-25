defmodule MojaUI.Examples.Marker.Shimmer do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Icon
  import MojaUI.Components.Marker

  @impl true
  def title, do: dgettext("examples", "Work in progress")

  @impl true
  def description,
    do: dgettext("examples", "A calm shine passes over the text until the work is done.")

  @impl true
  def update(assigns, socket) do
    {:ok, socket |> assign(assigns) |> assign_new(:working, fn -> true end)}
  end

  @impl true
  def handle_event("toggle", _params, socket) do
    {:noreply, update(socket, :working, &(not &1))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-lg flex-col items-start gap-4 p-6">
      <.marker role="status">
        <.marker_icon :if={not @working}><.icon name="check" /></.marker_icon>
        <.marker_content shimmer={@working}>
          {if @working,
            do: dgettext("examples", "Reading 12 invoices…"),
            else: dgettext("examples", "12 invoices read")}
        </.marker_content>
      </.marker>
      <.button
        id={"#{@id}-toggle"}
        variant="outline"
        size="sm"
        phx-click="toggle"
        phx-target={@myself}
      >
        {if @working, do: dgettext("examples", "Finish"), else: dgettext("examples", "Start again")}
      </.button>
    </div>
    """
  end
end
