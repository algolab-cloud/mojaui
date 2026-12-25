defmodule MojaUI.Examples.TagsInput.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Button
  import MojaUI.Components.Label
  import MojaUI.Components.TagsInput

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server sets the tags.")

  # The example route sends a tick every second, so browser tests can check
  # that the added tags stay across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: [], changes: 0)}

  @impl true
  def handle_event("set", %{"tags" => tags}, socket) do
    {:noreply, assign(socket, :value, String.split(tags, ",", trim: true))}
  end

  # phx-change on the form: the person's adding and removing.
  def handle_event("changed", %{"topics" => tags}, socket) do
    {:noreply,
     assign(socket,
       value: Enum.reject(tags, &(&1 == "")),
       changes: socket.assigns.changes + 1
     )}
  end

  def handle_event("changed", _params, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div id={@id} class="flex w-full max-w-sm flex-col gap-4">
      <form id={"#{@id}-form"} phx-change="changed" phx-target={@myself} class="grid gap-2">
        <.label for={"#{@id}-topics"}>{dgettext("examples", "Topics")}</.label>
        <.tags_input id={"#{@id}-topics"} name="topics" value={@value} />
      </form>
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-set"}
          phx-click="set"
          phx-value-tags="A,B"
          phx-target={@myself}
        >
          {dgettext("examples", "Set to A and B")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id={"#{@id}-clear"}
          phx-click="set"
          phx-value-tags=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id={"#{@id}-value"} class="font-medium text-foreground">{Enum.join(@value, ", ")}</span>
        <span id={"#{@id}-changes"} class="sr-only">{@changes}</span>
        <span id={"#{@id}-tick"} class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
