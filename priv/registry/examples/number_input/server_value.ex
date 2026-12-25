defmodule MojaUI.Examples.NumberInput.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Label
  import MojaUI.Components.NumberInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server can set the value and the input follows.")

  # The example route sends a tick every second, so browser tests can check
  # that the typed text stays across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  @impl true
  def handle_event("set", %{"number" => number}, socket) do
    {:noreply, assign(socket, :value, if(number == "", do: nil, else: number))}
  end

  # phx-change on the form: the person's typing and stepping.
  def handle_event("changed", %{"quantity" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex flex-col gap-4">
      <form id={"#{@id}-form"} phx-change="changed" phx-target={@myself} class="grid gap-2">
        <.label for={"#{@id}-quantity"}>{dgettext("examples", "Quantity")}</.label>
        <.number_input
          id={"#{@id}-quantity"}
          name="quantity"
          value={@value}
          min={0}
          max={10}
          class="max-w-xs"
        />
      </form>
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-set"}
          phx-click="set"
          phx-value-number="7"
          phx-target={@myself}
        >
          {dgettext("examples", "Set to 7")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-clear"}
          phx-click="set"
          phx-value-number=""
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
