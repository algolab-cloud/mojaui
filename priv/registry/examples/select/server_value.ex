defmodule MojaUI.Examples.Select.ServerValue do
  @moduledoc false
  use MojaUIDocs.Example

  import MojaUI.Components.Select
  import MojaUI.Components.Button

  @impl MojaUIDocs.Example
  def title, do: dgettext("examples", "Value set by the server")

  @impl MojaUIDocs.Example
  def description,
    do: dgettext("examples", "The server sets the chosen value.")

  # The example route sends a tick every second, so browser tests can check
  # that the list stays open across a server patch.
  @impl true
  def tick?, do: true

  @impl true
  def mount(socket), do: {:ok, assign(socket, tick: 0, value: nil, changes: 0)}

  @impl true
  def handle_event("set", %{"fruit" => value}, socket) do
    {:noreply, assign(socket, :value, if(value == "", do: nil, else: value))}
  end

  # on_change: the user's choice.
  def handle_event("changed", %{"value" => value}, socket) do
    {:noreply, assign(socket, value: value, changes: socket.assigns.changes + 1)}
  end

  @impl true
  def render(assigns) do
    assigns =
      assign(assigns, :fruits, [
        {dgettext("examples", "Apple"), "apple"},
        {dgettext("examples", "Banana"), "banana"},
        {dgettext("examples", "Mango"), "mango"},
        {dgettext("examples", "Orange"), "orange"},
        {dgettext("examples", "Pineapple"), "pineapple"}
      ])

    ~H"""
    <div id={@id} class="flex flex-col gap-4 p-6">
      <.select
        id="server-fruit"
        name="fruit"
        value={@value}
        label={dgettext("examples", "Fruit")}
        placeholder={dgettext("examples", "Select a fruit")}
        options={@fruits}
        on_change="changed"
        target={@myself}
        class="w-[180px]"
      />
      <div class="flex flex-wrap gap-2">
        <.button
          variant="outline"
          size="sm"
          id="server-set-mango"
          phx-click="set"
          phx-value-fruit="mango"
          phx-target={@myself}
        >
          {dgettext("examples", "Choose mango")}
        </.button>
        <.button
          variant="outline"
          size="sm"
          id="server-clear"
          phx-click="set"
          phx-value-fruit=""
          phx-target={@myself}
        >
          {dgettext("examples", "Clear")}
        </.button>
      </div>
      <p class="text-sm text-muted-foreground">
        {dgettext("examples", "Value on the server:")}
        <span id="server-value" class="font-medium text-foreground">{@value}</span>
        <span id="server-changes" class="sr-only">{@changes}</span>
        <span id="server-tick" class="sr-only">{@tick}</span>
      </p>
    </div>
    """
  end
end
