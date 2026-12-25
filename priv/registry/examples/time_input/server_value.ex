defmodule MojaUI.Examples.TimeInput.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Label
  import MojaUI.Components.TimeInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server sets the time.")

  # The example route sends a tick every second, so browser tests can check
  # that the typed text stays across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  @impl true
  def handle_event("set", %{"to" => value}, socket) do
    {:noreply, assign(socket, :value, if(value == "", do: nil, else: value))}
  end

  # phx-change on the form: the person's typing.
  def handle_event("changed", %{"time" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-xs flex-col gap-4">
      <form id={"#{@id}-form"} phx-change="changed" phx-target={@myself} class="grid gap-2">
        <.label id={"#{@id}-time-label"} for={"#{@id}-time"}>
          {dgettext("examples", "Meeting time")}
        </.label>
        <.time_input id={"#{@id}-time"} name="time" value={@value} />
      </form>
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-set"}
          phx-click="set"
          phx-value-to="14:30"
          phx-target={@myself}
        >
          {dgettext("examples", "Set to 14:30")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-clear"}
          phx-click="set"
          phx-value-to=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id={"#{@id}-value"} dir="ltr" class="font-medium text-foreground">{@value}</span>
        <span id={"#{@id}-changes"} class="sr-only">{@changes}</span>
        <span id={"#{@id}-tick"} class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
