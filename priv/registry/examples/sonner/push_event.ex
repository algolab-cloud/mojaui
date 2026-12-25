defmodule MojaUI.Examples.Sonner.PushEvent do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "From push_event")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server pushes a toast from any event.")

  # The raw event, without the MojaUI.Toast helper. Two seconds, so the
  # browser test can watch it hide.
  @impl true
  def handle_event("show", _params, socket) do
    {:noreply,
     push_event(socket, "moja:toast", %{
       title: dgettext("examples", "Event has been created"),
       description: dgettext("examples", "Sunday, December 03, 2023 at 9:00 AM"),
       duration: 2000
     })}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id}>
      <.button id="sonner-push" variant="outline" phx-click="show" phx-target={@myself}>
        {dgettext("examples", "Show toast")}
      </.button>
    </div>
    """
  end
end
