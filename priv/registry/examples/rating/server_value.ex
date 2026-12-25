defmodule MojaUI.Examples.Rating.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Rating

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server sets and clears the rating.")

  # The example route sends a tick every second, so browser tests can check
  # that the chosen star stays across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  @impl true
  def handle_event("set", %{"score" => score}, socket) do
    {:noreply, assign(socket, :value, if(score == "", do: nil, else: score))}
  end

  def handle_event("changed", %{"score" => score}, socket) do
    {:noreply,
     assign(socket,
       value: if(score == "", do: nil, else: score),
       changes: socket.assigns.changes + 1
     )}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4">
      <form id={"#{@id}-form"} phx-change="changed" phx-target={@myself}>
        <.rating
          id={"#{@id}-score"}
          name="score"
          value={@value}
          clearable
          label={dgettext("examples", "Your visit")}
        />
      </form>
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-set"}
          phx-click="set"
          phx-value-score="4"
          phx-target={@myself}
        >
          {dgettext("examples", "Set to 4")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-clear"}
          phx-click="set"
          phx-value-score=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id={"#{@id}-value"} class="font-medium text-foreground">{@value}</span>
        <span id={"#{@id}-changes"} class="sr-only">{@changes}</span>
        <span id={"#{@id}-tick"} class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
