defmodule MojaUI.Examples.Toggle.ServerSet do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Toggle
  import MojaUI.Components.Button
  import MojaUI.Components.Icon

  @impl true
  def title, do: dgettext("examples", "Owned by the server")

  @impl true
  def description,
    do: dgettext("examples", "The server presses and releases it.")

  # Ticked once a second, so the browser tests can check that the pressed state
  # holds across server patches.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, pressed: false, changes: 0)}

  @impl true
  def handle_event("change", %{"value" => "bold", "pressed" => pressed}, socket) do
    {:noreply, assign(socket, pressed: pressed == "true", changes: socket.assigns.changes + 1)}
  end

  def handle_event("server-set", %{"pressed" => pressed}, socket),
    do: {:noreply, assign(socket, :pressed, pressed == "true")}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col items-start gap-3 p-6" data-tick={@tick}>
      <.toggle
        id="toggle-server"
        value="bold"
        pressed={@pressed}
        on_change="change"
        target={@myself}
        variant="outline"
        label={dgettext("examples", "Bold")}
      >
        <.icon name="bold" />
      </.toggle>
      <div class="flex flex-wrap gap-2">
        <.button
          id="toggle-server-on"
          variant="outline"
          size="sm"
          phx-click="server-set"
          phx-value-pressed="true"
          phx-target={@myself}
        >
          {dgettext("examples", "Press from the server")}
        </.button>
        <.button
          id="toggle-server-off"
          variant="ghost"
          size="sm"
          phx-click="server-set"
          phx-value-pressed="false"
          phx-target={@myself}
        >
          {dgettext("examples", "Release from the server")}
        </.button>
      </div>
      <p id="toggle-server-state" class="text-sm text-muted-foreground">
        {if @pressed,
          do: dgettext("examples", "The server sees the toggle pressed."),
          else: dgettext("examples", "The server sees the toggle not pressed.")}
      </p>
      <p id="toggle-server-changes" class="text-sm text-muted-foreground">
        {dgettext("examples", "Changes by the person: %{count}", count: @changes)}
      </p>
    </div>
    """
  end
end
